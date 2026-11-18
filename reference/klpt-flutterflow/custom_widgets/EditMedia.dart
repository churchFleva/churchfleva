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

import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;
import 'package:video_player/video_player.dart';
import 'package:blurhash_dart/blurhash_dart.dart' as blurhash_lib;
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class EditMedia extends StatefulWidget {
  const EditMedia({
    super.key,
    this.width,
    this.height,
    this.onSend,
    required this.maxVideoMinutes,
    required this.maxVideoSizeMB,
    this.maxVideos,
    this.maxImages,
    this.mediaSendButton,
    this.buttonsColor,
    this.buttonFontsColor,
  });

  final double? width;
  final double? height;
  final Future Function(List<FFUploadedFile> mediaFiles, String? caption,
      List<String>? blurhashes, List<FFUploadedFile>? thumbnails)? onSend;
  final int maxVideoMinutes;
  final int maxVideoSizeMB;
  final int? maxVideos;
  final int? maxImages;
  final Widget? mediaSendButton;
  final Color? buttonsColor;
  final Color? buttonFontsColor;

  @override
  State<EditMedia> createState() => _EditMediaState();
}

class _EditMediaState extends State<EditMedia> with WidgetsBindingObserver {
  // Media State
  final List<Uint8List> _imageList = [];
  final List<File> _videoFiles = [];
  final List<VideoPlayerController?> _videoControllers = [];
  final List<String> _blurhashes = [];
  final TextEditingController _captionController = TextEditingController();
  bool _isProcessing = false;
  bool _isUploading = false;
  double _uploadProgress = 0;
  bool? _uploadSuccess;
  int _currentPageIndex = 0;
  final PageController _pageController = PageController();

  int _currentVideoIndex = 0;

  // Camera State
  CameraController? _cameraController;
  bool _cameraInitialized = false;

  // Video Editing State
  List<bool> _isVideoPlaying = [];
  bool _showEditor = false;
  List<Duration> _startTrims = [];
  List<Duration> _endTrims = [];
  List<Duration> _originalDurations = [];
  List<int> _originalFileSizes = [];
  List<List<Uint8List>> _thumbnailsList = [];
  List<File?> _editedVideoFiles = [];
  List<double> _playbackSpeeds = [];
  bool _showSpeedOptions = false;
  List<bool> _isMuted = [];
  List<double> _volumes = [];

  // Constants
  static const _thumbnailSize = Size(300, 300);
  static const _blurhashSize = Size(32, 32);
  static const _thumbnailCount = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _openPicker();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (var controller in _videoControllers) {
      controller?.dispose();
    }
    _captionController.dispose();
    _pageController.dispose();
    _disposeCamera();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _disposeCamera();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    if (_cameraInitialized) return;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _cameraController = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController?.initialize();
      if (mounted) {
        setState(() => _cameraInitialized = true);
      }
    } catch (e) {
      debugPrint("Camera init error: $e");
      if (mounted) {
        _showErrorSnackbar("Camera initialization failed");
      }
    }
  }

  void _disposeCamera() {
    _cameraController?.dispose();
    _cameraController = null;
    _cameraInitialized = false;
  }

  Future<void> _openPicker() async {
    setState(() => _isProcessing = true);

    try {
      final List<AssetEntity>? assets = await AssetPicker.pickAssets(
        context,
        pickerConfig: AssetPickerConfig(
          maxAssets: (widget.maxVideos ?? 0) + (widget.maxImages ?? 0),
          requestType: RequestType.common,
          filterOptions: FilterOptionGroup(
            videoOption: FilterOption(
              durationConstraint: DurationConstraint(
                max: Duration(minutes: widget.maxVideoMinutes),
              ),
            ),
          ),
          specialPickerType: SpecialPickerType.wechatMoment,
          specialItemPosition: SpecialItemPosition.prepend,
          textDelegate: const EnglishAssetPickerTextDelegate(),
          specialItemBuilder: (context, _, __) => _buildCameraPreviewTile(),
        ),
      );

      if (assets != null && assets.isNotEmpty) {
        await _processSelectedAssets(assets);
      } else if (assets == null &&
          _imageList.isEmpty &&
          _videoFiles.isEmpty &&
          mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorSnackbar("Failed to pick media: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Widget _buildCameraPreviewTile() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openCamera,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_cameraController != null && _cameraInitialized)
              CameraPreview(_cameraController!)
            else
              Container(
                color: Colors.black,
                child: const Center(
                  child: Icon(Icons.camera_alt, size: 42, color: Colors.grey),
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
      final AssetEntity? entity = await CameraPicker.pickFromCamera(
        context,
        pickerConfig: CameraPickerConfig(
          enableAudio: true,
          textDelegate: const EnglishCameraPickerTextDelegate(),
          preferredLensDirection: CameraLensDirection.back,
          maximumRecordingDuration: Duration(minutes: widget.maxVideoMinutes),
        ),
      );

      if (entity != null) {
        await _processSelectedAssets([entity]);
      }
    } catch (e) {
      _showErrorSnackbar("Camera error: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _processSelectedAssets(List<AssetEntity> assets) async {
    setState(() => _isProcessing = true);

    try {
      // Clear previous state
      for (var controller in _videoControllers) {
        controller?.dispose();
      }
      _imageList.clear();
      _videoFiles.clear();
      _videoControllers.clear();
      _isVideoPlaying.clear();
      _startTrims.clear();
      _endTrims.clear();
      _originalDurations.clear();
      _originalFileSizes.clear();
      _thumbnailsList.clear();
      _editedVideoFiles.clear();
      _playbackSpeeds.clear();
      _isMuted.clear();
      _volumes.clear();
      _blurhashes.clear();

      // Process each asset
      for (var asset in assets) {
        final file = await asset.file;
        if (file != null) {
          if (asset.type == AssetType.video &&
              (widget.maxVideos == null ||
                  _videoFiles.length < widget.maxVideos!)) {
            _videoFiles.add(file);
            _isVideoPlaying.add(false);
            _playbackSpeeds.add(1.0);
            _isMuted.add(false);
            _volumes.add(1.0);
            _editedVideoFiles.add(null);
          } else if (asset.type == AssetType.image &&
              (widget.maxImages == null ||
                  _imageList.length < widget.maxImages!)) {
            final bytes = await file.readAsBytes();
            _imageList.add(bytes);
          }
        }
      }

      // Initialize video controllers and generate thumbnails
      if (_videoFiles.isNotEmpty) {
        await _loadVideo(0);
        for (int i = 0; i < _videoFiles.length; i++) {
          _originalFileSizes.add(await _videoFiles[i].length());
          _originalDurations.add(_videoControllers[i]!.value.duration);
          _startTrims.add(Duration.zero);
          _endTrims.add(_videoControllers[i]!.value.duration);
          _thumbnailsList.add([]);
          _generateBlurHash(i);
          _generateThumbnails(i);
        }
      }

      // Generate blurhashes for images
      for (int i = 0; i < _imageList.length; i++) {
        final hash = await _generateBlurHashForImage(_imageList[i]);
        _blurhashes.add(hash ?? "");
      }
    } catch (e) {
      _showErrorSnackbar("Media processing error: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _loadVideo(int index) async {
    if (index < 0 || index >= _videoFiles.length) return;

    _videoControllers[index]?.dispose();

    setState(() {
      _currentVideoIndex = index;
      _showEditor = false;
    });

    _videoControllers.insert(
        index, VideoPlayerController.file(_videoFiles[index]));
    await _videoControllers[index]!.initialize();
    await _videoControllers[index]!
        .setVolume(_isMuted[index] ? 0.0 : _volumes[index]);
    await _videoControllers[index]!.play();
    setState(() => _isVideoPlaying[index] = true);
  }

  Future<String?> _generateBlurHashForImage(Uint8List imageBytes) async {
    try {
      final decoded = img.decodeImage(imageBytes);
      if (decoded == null) return null;

      final resized = img.copyResize(
        decoded,
        width: decoded.width,
        height: decoded.height,
      );

      final hash = blurhash_lib.BlurHash.encode(
        resized,
        numCompX: 4,
        numCompY: 3,
      ).hash;

      return hash;
    } catch (e) {
      debugPrint("BlurHash error: $e");
      return null;
    }
  }

  Future<void> _generateBlurHash(int index) async {
    if (index < 0 || index >= _videoFiles.length) return;

    try {
      final thumbnails = await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(
          video: pve.EditorVideo.file(_videoFiles[index]),
          outputFormat: pve.ThumbnailFormat.jpeg,
          timestamps: [Duration.zero],
          outputSize: _blurhashSize,
          boxFit: pve.ThumbnailBoxFit.cover,
        ),
      );

      if (thumbnails.isNotEmpty) {
        final image = img.decodeImage(thumbnails.first);
        if (image != null) {
          final blurHash = blurhash_lib.BlurHash.encode(
            image,
            numCompX: 4,
            numCompY: 3,
          );
          if (mounted) {
            setState(() => _blurhashes.add(blurHash.hash));
          }
        }
      }
    } catch (e) {
      debugPrint("Blurhash generation error: $e");
      if (mounted) {
        setState(
            () => _blurhashes.add("L5H2EC=PM+yV0g-mq.wG9c010J}I")); // Fallback
      }
    }
  }

  Future<void> _generateThumbnails(int index) async {
    if (index < 0 ||
        index >= _videoFiles.length ||
        _videoControllers[index] == null) return;

    final duration = _videoControllers[index]!.value.duration;
    final totalSeconds = duration.inSeconds;
    final interval = totalSeconds ~/ _thumbnailCount;

    try {
      final List<Duration> timestamps = [];
      for (int i = 0; i < _thumbnailCount; i++) {
        final timeMs = (i * interval * 1000).clamp(0, duration.inMilliseconds);
        timestamps.add(Duration(milliseconds: timeMs));
      }

      final thumbnails = await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(
          video: pve.EditorVideo.file(_videoFiles[index]),
          outputFormat: pve.ThumbnailFormat.jpeg,
          timestamps: timestamps,
          outputSize: _thumbnailSize,
          boxFit: pve.ThumbnailBoxFit.cover,
        ),
      );

      if (mounted) {
        setState(() => _thumbnailsList[index] = thumbnails);
      }
    } catch (e) {
      debugPrint("Thumbnail generation error: $e");
    }
  }

  Future<void> _togglePlayPause() async {
    if (_currentPageIndex >= _imageList.length + _videoFiles.length) return;

    // Handle video play/pause
    if (_currentPageIndex >= _imageList.length) {
      final videoIndex = _currentPageIndex - _imageList.length;
      if (_isVideoPlaying[videoIndex]) {
        await _videoControllers[videoIndex]!.pause();
        setState(() => _isVideoPlaying[videoIndex] = false);
      } else {
        await _videoControllers[videoIndex]!.play();
        setState(() => _isVideoPlaying[videoIndex] = true);
      }
    }
  }

  Future<void> _openEditor() async {
    if (_currentPageIndex >= _imageList.length + _videoFiles.length) return;

    setState(() => _isProcessing = true);

    try {
      // Handle image editing
      if (_currentPageIndex < _imageList.length) {
        final editedImage = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProImageEditor.memory(
              _imageList[_currentPageIndex],
              callbacks: ProImageEditorCallbacks(
                onImageEditingComplete: (Uint8List? editedBytes) async {
                  Navigator.pop(context, editedBytes);
                },
                onCloseEditor: (mode) {
                  Navigator.pop(context);
                },
              ),
              configs: const ProImageEditorConfigs(
                designMode: ImageEditorDesignMode.material,
              ),
            ),
          ),
        );

        if (editedImage != null && mounted) {
          setState(() {
            _imageList[_currentPageIndex] = editedImage;
          });

          final hash = await _generateBlurHashForImage(editedImage);
          if (hash != null && mounted) {
            setState(() {
              _blurhashes[_currentPageIndex] = hash;
            });
          }
        }
      }
      // Handle video editing
      else {
        final videoIndex = _currentPageIndex - _imageList.length;
        setState(() {
          _showEditor = true;
          _isVideoPlaying[videoIndex] = false;
        });
        await _videoControllers[videoIndex]?.pause();
      }
    } catch (e) {
      _showErrorSnackbar("Editor error: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _trimVideo() async {
    final videoIndex = _currentPageIndex - _imageList.length;
    if (videoIndex < 0 || videoIndex >= _videoFiles.length) return;

    final minDuration = const Duration(seconds: 1);
    if ((_endTrims[videoIndex] - _startTrims[videoIndex]) < minDuration) {
      _showErrorSnackbar("Minimum trim duration is 1 second");
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final task = pve.RenderVideoModel(
        outputFormat: pve.VideoOutputFormat.mp4,
        video: pve.EditorVideo.file(_videoFiles[videoIndex]!),
        enableAudio: !_isMuted[videoIndex],
        startTime: _startTrims[videoIndex],
        endTime: _endTrims[videoIndex],
        playbackSpeed: _playbackSpeeds[videoIndex],
      );

      final tempDir = await getTemporaryDirectory();
      final outputPath =
          '${tempDir.path}/edited_${path.basename(_videoFiles[videoIndex]!.path)}';

      await pve.ProVideoEditor.instance.renderVideoToFile(outputPath, task);
      final outputFile = File(outputPath);

      setState(() => _editedVideoFiles[videoIndex] = outputFile);
      await _loadVideo(videoIndex);
    } catch (e) {
      _showErrorSnackbar("Failed to edit video: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _toggleMute() async {
    final videoIndex = _currentPageIndex - _imageList.length;
    if (videoIndex < 0 || videoIndex >= _videoControllers.length) return;

    setState(() {
      _isMuted[videoIndex] = !_isMuted[videoIndex];
      _volumes[videoIndex] = _isMuted[videoIndex] ? 0.0 : 1.0;
    });

    await _videoControllers[videoIndex]!.setVolume(_volumes[videoIndex]);
  }

  Future<void> _setPlaybackSpeed(double speed) async {
    final videoIndex = _currentPageIndex - _imageList.length;
    if (videoIndex < 0 || videoIndex >= _videoControllers.length) return;

    setState(() {
      _playbackSpeeds[videoIndex] = speed;
      _showSpeedOptions = false;
    });

    await _videoControllers[videoIndex]!.setPlaybackSpeed(speed);
    if (_isVideoPlaying[videoIndex]) {
      await _videoControllers[videoIndex]!.play();
    }
  }

  Future<(FFUploadedFile, FFUploadedFile, String)> _generateVideoUploadData(
      File file) async {
    final thumbnails = await pve.ProVideoEditor.instance.getThumbnails(
      pve.ThumbnailConfigs(
        video: pve.EditorVideo.file(file),
        outputFormat: pve.ThumbnailFormat.jpeg,
        timestamps: [Duration.zero],
        outputSize: _thumbnailSize,
        boxFit: pve.ThumbnailBoxFit.cover,
      ),
    );

    if (thumbnails.isEmpty) {
      throw Exception("Failed to generate thumbnail");
    }

    final image = img.decodeImage(thumbnails.first)!;
    final blurhash =
        blurhash_lib.BlurHash.encode(image, numCompX: 4, numCompY: 3).hash;

    final videoBytes = await file.readAsBytes();
    final videoUpload = FFUploadedFile(
      name: path.basename(file.path),
      bytes: videoBytes,
    );

    final thumbnailUpload = FFUploadedFile(
      name: 'thumbnail_${path.basename(file.path)}.jpg',
      bytes: thumbnails.first,
    );

    return (videoUpload, thumbnailUpload, blurhash);
  }

  Future<void> _sendMedia() async {
    if ((_imageList.isEmpty && _videoFiles.isEmpty) || widget.onSend == null)
      return;

    setState(() {
      _isProcessing = false;
      _isUploading = true;
      _uploadProgress = 0;
    });

    try {
      // Simulate upload progress (0-50%)
      for (int i = 1; i <= 50; i++) {
        await Future.delayed(const Duration(milliseconds: 30));
        if (mounted) {
          setState(() => _uploadProgress = i.toDouble());
        }
      }

      // Generate upload data for all media
      final List<FFUploadedFile> mediaUploads = [];
      final List<FFUploadedFile> thumbnailUploads = [];
      final List<String> blurhashes = [];

      // Process images
      for (int i = 0; i < _imageList.length; i++) {
        final imageUpload = FFUploadedFile(
          name: "image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg",
          bytes: _imageList[i],
        );
        mediaUploads.add(imageUpload);
        blurhashes.add(_blurhashes[i]);

        // For images, use the image itself as thumbnail
        thumbnailUploads.add(imageUpload);
      }

      // Process videos
      for (int i = 0; i < _videoFiles.length; i++) {
        final File finalFile = _editedVideoFiles[i] ?? _videoFiles[i];
        final (videoUpload, thumbnailUpload, blurhash) =
            await _generateVideoUploadData(finalFile);
        mediaUploads.add(videoUpload);
        thumbnailUploads.add(thumbnailUpload);
        blurhashes.add(blurhash);
      }

      // Call completion handler
      await widget.onSend!(
        mediaUploads,
        _captionController.text.trim().isEmpty
            ? null
            : _captionController.text.trim(),
        blurhashes,
        thumbnailUploads,
      );

      setState(() {
        _uploadProgress = 100;
        _uploadSuccess = true;
      });

      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _uploadSuccess = false;
      });
      _showErrorSnackbar("Failed to send media: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  void _showErrorSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  Widget _buildEditorUI() {
    final videoIndex = _currentPageIndex - _imageList.length;
    if (videoIndex < 0 || videoIndex >= _videoFiles.length) return Container();

    return Column(
      children: [
        // Thumbnail Strip with Trim Slider
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            children: [
              SizedBox(
                height: 60,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _thumbnailsList[videoIndex].length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            child: Image.memory(
                              _thumbnailsList[videoIndex][index],
                              fit: BoxFit.cover,
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      left: 0,
                      child: Container(
                        width: _startTrims[videoIndex].inMilliseconds /
                            _originalDurations[videoIndex].inMilliseconds *
                            MediaQuery.of(context).size.width,
                        height: 60,
                        color: Colors.black.withOpacity(0.6),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: Container(
                        width: (1 -
                                _endTrims[videoIndex].inMilliseconds /
                                    _originalDurations[videoIndex]
                                        .inMilliseconds) *
                            MediaQuery.of(context).size.width,
                        height: 60,
                        color: Colors.black.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              RangeSlider(
                values: RangeValues(
                  _startTrims[videoIndex].inMilliseconds.toDouble(),
                  _endTrims[videoIndex].inMilliseconds.toDouble(),
                ),
                max: _originalDurations[videoIndex].inMilliseconds.toDouble(),
                min: 0,
                onChanged: (values) {
                  setState(() {
                    _startTrims[videoIndex] =
                        Duration(milliseconds: values.start.toInt());
                    _endTrims[videoIndex] =
                        Duration(milliseconds: values.end.toInt());
                  });
                  _videoControllers[videoIndex]
                      ?.seekTo(_startTrims[videoIndex]);
                },
                activeColor: widget.buttonsColor ?? Colors.blueAccent,
                inactiveColor: Colors.grey,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_startTrims[videoIndex]),
                      style: TextStyle(
                          color: widget.buttonFontsColor ?? Colors.white),
                    ),
                    Text(
                      _formatDuration(_endTrims[videoIndex]),
                      style: TextStyle(
                          color: widget.buttonFontsColor ?? Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Trim Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.buttonsColor ?? Colors.blueAccent,
              foregroundColor: widget.buttonFontsColor ?? Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _trimVideo,
            child: const Text('APPLY CHANGES'),
          ),
        ),

        // Additional Options
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  _isMuted[videoIndex] ? Icons.volume_off : Icons.volume_up,
                  color: widget.buttonFontsColor ?? Colors.white,
                ),
                onPressed: _toggleMute,
              ),
              IconButton(
                icon: Icon(
                  Icons.speed,
                  color: widget.buttonFontsColor ?? Colors.white,
                ),
                onPressed: () {
                  setState(() => _showSpeedOptions = !_showSpeedOptions);
                },
              ),
              TextButton(
                onPressed: () {
                  setState(() => _showEditor = false);
                },
                child: Text(
                  'CANCEL',
                  style: TextStyle(
                    color: widget.buttonFontsColor ?? Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Speed Options
        if (_showSpeedOptions)
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                return ChoiceChip(
                  label: Text('${speed}x'),
                  selected: _playbackSpeeds[videoIndex] == speed,
                  onSelected: (selected) => _setPlaybackSpeed(speed),
                  selectedColor: widget.buttonsColor ?? Colors.blueAccent,
                  labelStyle: TextStyle(
                    color: _playbackSpeeds[videoIndex] == speed
                        ? widget.buttonFontsColor ?? Colors.white
                        : Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildMediaPreview() {
    if (_currentPageIndex < _imageList.length) {
      // Image preview
      return InteractiveViewer(
        panEnabled: true,
        minScale: 1,
        maxScale: 3,
        child: Center(
          child: Image.memory(
            _imageList[_currentPageIndex],
            fit: BoxFit.contain,
          ),
        ),
      );
    } else {
      // Video preview
      final videoIndex = _currentPageIndex - _imageList.length;
      if (videoIndex >= _videoControllers.length ||
          _videoControllers[videoIndex] == null) {
        return Container();
      }

      return Stack(
        children: [
          if (_videoControllers[videoIndex] != null &&
              _videoControllers[videoIndex]!.value.isInitialized)
            Center(
              child: AspectRatio(
                aspectRatio: _videoControllers[videoIndex]!.value.aspectRatio,
                child: VideoPlayer(_videoControllers[videoIndex]!),
              ),
            ),

          // Play/Pause Button
          Center(
            child: AnimatedOpacity(
              opacity: _isVideoPlaying[videoIndex] ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Icon(
                    Icons.play_arrow,
                    size: 48,
                    color: widget.buttonFontsColor ?? Colors.white,
                  ),
                ),
              ),
            ),
          ),

          // Progress Indicator
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: VideoProgressIndicator(
              _videoControllers[videoIndex]!,
              allowScrubbing: true,
              colors: VideoProgressColors(
                playedColor: widget.buttonsColor ?? Colors.blueAccent,
                bufferedColor: Colors.grey[600]!,
                backgroundColor: Colors.grey[800]!,
              ),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildEditButton() {
    if (_currentPageIndex >= _imageList.length + _videoFiles.length) {
      return Container();
    }

    return GestureDetector(
      onTap: _openEditor,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: _currentPageIndex < _imageList.length
                  ? DecorationImage(
                      image: MemoryImage(_imageList[_currentPageIndex]),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.5),
                        BlendMode.darken,
                      ),
                    )
                  : _thumbnailsList[_currentPageIndex - _imageList.length]
                          .isNotEmpty
                      ? DecorationImage(
                          image: MemoryImage(_thumbnailsList[
                                  _currentPageIndex - _imageList.length]
                              .first),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.black.withOpacity(0.5),
                            BlendMode.darken,
                          ),
                        )
                      : null,
              color: _currentPageIndex >= _imageList.length &&
                      _thumbnailsList[_currentPageIndex - _imageList.length]
                          .isEmpty
                  ? Colors.black.withOpacity(0.5)
                  : null,
            ),
          ),
          Icon(
            Icons.edit,
            color: widget.buttonFontsColor ?? Colors.white,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildMediaSelector() {
    if (_imageList.length + _videoFiles.length <= 1) return Container();

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _imageList.length + _videoFiles.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              setState(() => _currentPageIndex = index);
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _currentPageIndex == index
                      ? widget.buttonsColor ?? Colors.blueAccent
                      : Colors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (index < _imageList.length)
                    Image.memory(
                      _imageList[index],
                      fit: BoxFit.cover,
                    )
                  else if (_thumbnailsList[index - _imageList.length]
                      .isNotEmpty)
                    Image.memory(
                      _thumbnailsList[index - _imageList.length].first,
                      fit: BoxFit.cover,
                    ),
                  Center(
                    child: Icon(
                      index < _imageList.length ? Icons.image : Icons.videocam,
                      color: widget.buttonFontsColor ?? Colors.white,
                      size: 24,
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

  Widget _buildUploadStatusOverlay() {
    if (!_isProcessing && !_isUploading && _uploadSuccess == null) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        // Blurred thumbnail background
        Positioned.fill(
          child: _currentPageIndex < _imageList.length
              ? Image.memory(
                  _imageList[_currentPageIndex],
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.6),
                  colorBlendMode: BlendMode.darken,
                )
              : _thumbnailsList[_currentPageIndex - _imageList.length]
                      .isNotEmpty
                  ? Image.memory(
                      _thumbnailsList[_currentPageIndex - _imageList.length]
                          .first,
                      fit: BoxFit.cover,
                      color: Colors.black.withOpacity(0.6),
                      colorBlendMode: BlendMode.darken,
                    )
                  : Container(color: Colors.black),
        ),

        // Overlay content
        Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _uploadSuccess == true
                ? Column(
                    key: const ValueKey('success'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle,
                          color: Colors.green, size: 64),
                      const SizedBox(height: 12),
                      Text(
                        "Upload Successful!",
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                : _uploadSuccess == false
                    ? Column(
                        key: const ValueKey('failure'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 64),
                          const SizedBox(height: 12),
                          Text(
                            "Upload Failed",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _uploadSuccess = null;
                                _isUploading = true;
                              });
                              _sendMedia();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  widget.buttonsColor ?? Colors.blueAccent,
                            ),
                            child: const Text("Retry"),
                          )
                        ],
                      )
                    : Column(
                        key: const ValueKey('progress'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: _isUploading ? _uploadProgress / 100 : null,
                            color: widget.buttonsColor ?? Colors.blueAccent,
                          ),
                          const SizedBox(height: 16),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _isProcessing
                                  ? "Processing..."
                                  : "Uploading... ${_uploadProgress.toStringAsFixed(0)}%",
                              key: ValueKey<String>(
                                  _isProcessing ? 'compress' : 'upload'),
                              style: TextStyle(
                                color: widget.buttonFontsColor ?? Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Loading/Upload Status Overlay
            _buildUploadStatusOverlay(),

            // Main Content
            if (!_isProcessing &&
                !_isUploading &&
                (_imageList.isNotEmpty || _videoFiles.isNotEmpty)) ...[
              // Media Viewer
              PageView.builder(
                controller: _pageController,
                itemCount: _imageList.length + _videoFiles.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPageIndex = index;
                    _showEditor = false;
                  });
                  // Pause any playing video when switching pages
                  if (index >= _imageList.length) {
                    final videoIndex = index - _imageList.length;
                    if (_isVideoPlaying[videoIndex]) {
                      _videoControllers[videoIndex]?.pause();
                      setState(() => _isVideoPlaying[videoIndex] = false);
                    }
                  }
                },
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: _togglePlayPause,
                    child: _buildMediaPreview(),
                  );
                },
              ),

              // Media Selector (when multiple media items)
              Positioned(
                top: 16,
                left: 0,
                right: 0,
                child: _buildMediaSelector(),
              ),

              // Top App Bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: widget.buttonFontsColor ?? Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  actions: [
                    if (_currentPageIndex >= _imageList.length &&
                        _editedVideoFiles[
                                _currentPageIndex - _imageList.length] !=
                            null)
                      IconButton(
                        icon: Icon(
                          Icons.undo,
                          color: widget.buttonFontsColor ?? Colors.white,
                        ),
                        onPressed: () {
                          final videoIndex =
                              _currentPageIndex - _imageList.length;
                          _loadVideo(videoIndex);
                          setState(() {
                            _editedVideoFiles[videoIndex] = null;
                            _startTrims[videoIndex] = Duration.zero;
                            _endTrims[videoIndex] =
                                _originalDurations[videoIndex];
                          });
                        },
                      ),
                  ],
                ),
              ),

              // Bottom Controls
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.black.withOpacity(0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      if (_showEditor && _currentPageIndex >= _imageList.length)
                        _buildEditorUI()
                      else
                        Row(
                          children: [
                            _buildEditButton(),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _captionController,
                                style: TextStyle(
                                    color: widget.buttonFontsColor ??
                                        Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'Add a caption...',
                                  hintStyle: TextStyle(
                                    color: (widget.buttonFontsColor ??
                                            Colors.white)
                                        .withOpacity(0.7),
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  filled: true,
                                  fillColor: Colors.black.withOpacity(0.3),
                                ),
                                maxLines: 2,
                                minLines: 1,
                              ),
                            ),
                            const SizedBox(width: 12),
                            widget.mediaSendButton ??
                                IconButton(
                                  icon: Icon(
                                    Icons.send,
                                    color: widget.buttonsColor ??
                                        Colors.blueAccent,
                                    size: 28,
                                  ),
                                  onPressed: _sendMedia,
                                ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              // Media Counter
              if (_imageList.length + _videoFiles.length > 1)
                Positioned(
                  top: 80,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentPageIndex + 1}/${_imageList.length + _videoFiles.length}',
                      style: TextStyle(
                        color: widget.buttonFontsColor ?? Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
            ],

            // Empty State
            if (!_isProcessing &&
                !_isUploading &&
                _imageList.isEmpty &&
                _videoFiles.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            widget.buttonsColor ?? Colors.blueAccent,
                        foregroundColor:
                            widget.buttonFontsColor ?? Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _openPicker,
                      child: const Text(
                        "SELECT MEDIA",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            widget.buttonsColor ?? Colors.blueAccent,
                        foregroundColor:
                            widget.buttonFontsColor ?? Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _openCamera,
                      child: const Text(
                        "USE CAMERA",
                        style: TextStyle(fontSize: 16),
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