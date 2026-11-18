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

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:blurhash_dart/blurhash_dart.dart';

class EditImage extends StatefulWidget {
  const EditImage({
    super.key,
    this.width,
    this.height,
    this.onSend,
    this.buttonsColor,
    this.buttonFontsColor,
    required this.maxImages,
  });

  final double? width;
  final double? height;
  final Future Function(List<FFUploadedFile> images, String? caption,
      List<String>? blurhashes)? onSend;
  final Color? buttonsColor;
  final Color? buttonFontsColor;
  final int maxImages;

  @override
  State<EditImage> createState() => _EditImageState();
}

class _EditImageState extends State<EditImage> with WidgetsBindingObserver {
  // Image handling
  final List<Uint8List> _imageList = [];
  final List<String> _blurhashes = [];
  final TextEditingController _captionController = TextEditingController();

  // UI state
  bool _isProcessing = false;
  int _currentPageIndex = 0;
  final PageController _pageController = PageController();

  // Camera handling
  CameraController? _cameraController;
  bool _cameraInitialized = false;
  bool _isEditorOpen = false;

  // Performance optimization
  bool _isWeakDevice = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkDevicePerformance().then((_) {
      _initializeCamera();
      _openPicker();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
    } else if (state == AppLifecycleState.resumed && !_isEditorOpen) {
      _initializeCamera();
    }
  }

  Future<void> _checkDevicePerformance() async {
    final deviceInfo = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        // Check for weak devices based on model and system memory
        _isWeakDevice =
            androidInfo.systemFeatures.contains('android.hardware.ram.low') ||
                androidInfo.model.toLowerCase().contains("a-series");
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        // iPhone 8 or older (A11 chip or earlier)
        _isWeakDevice = iosInfo.utsname.machine.contains("iPhone10,") ||
            iosInfo.utsname.machine.contains("iPhone9,");
      }

      if (_isWeakDevice && mounted) {
        debugPrint('Optimizing for weak device performance');
      }
    } catch (e) {
      debugPrint('Device info error: $e');
    }
  }

  Future<void> _initializeCamera() async {
    if (_cameraInitialized || _isEditorOpen) return;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _cameraController = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        _isWeakDevice ? ResolutionPreset.low : ResolutionPreset.medium,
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
    if (_isEditorOpen) return;
    _cameraController?.dispose();
    _cameraController = null;
    _cameraInitialized = false;
  }

  Future<void> _openPicker() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final List<AssetEntity>? assets = await AssetPicker.pickAssets(
        context,
        pickerConfig: AssetPickerConfig(
          maxAssets: widget.maxImages,
          requestType: RequestType.image,
          specialPickerType: SpecialPickerType.wechatMoment,
          specialItemPosition: SpecialItemPosition.prepend,
          textDelegate: const EnglishAssetPickerTextDelegate(),
          specialItemBuilder: (context, _, __) => _buildCameraPreviewTile(),
        ),
      );

      if (assets != null && assets.isNotEmpty) {
        await _processSelectedAssets(assets);
      } else if (assets == null && _imageList.isEmpty && mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorSnackbar("Failed to pick images: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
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
        pickerConfig: const CameraPickerConfig(
          enableAudio: false,
          textDelegate: EnglishCameraPickerTextDelegate(),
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
      _imageList.clear();
      _blurhashes.clear();

      for (var asset in assets) {
        final file = await asset.file;
        if (file != null) {
          final bytes = await file.readAsBytes();
          final compressedImage = await _compressImage(bytes);
          final blurHash = await _generateBlurHash(compressedImage);

          if (blurHash != null) {
            _blurhashes.add(blurHash);
            _imageList.add(compressedImage);
          }
        }
      }
    } catch (e) {
      _showErrorSnackbar("Processing error: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<Uint8List> _compressImage(Uint8List imageBytes) async {
    try {
      return await FlutterImageCompress.compressWithList(
        imageBytes,
        minWidth: _isWeakDevice ? 720 : 1080,
        minHeight: _isWeakDevice ? 1280 : 1920,
        quality: 85,
        format: CompressFormat.jpeg,
      );
    } catch (e) {
      debugPrint("Compression error: $e");
      return imageBytes;
    }
  }

  Future<String?> _generateBlurHash(Uint8List imageBytes) async {
    try {
      final decoded = img.decodeImage(imageBytes);
      if (decoded == null) return null;

      final resized = img.copyResize(
        decoded,
        width: _isWeakDevice ? 32 : 64, // Smaller for weak devices
        height: _isWeakDevice ? 32 : 64,
      );

      return BlurHash.encode(
        resized,
        numCompX: 4,
        numCompY: 3,
      ).hash;
    } catch (e) {
      debugPrint("BlurHash error: $e");
      return null;
    }
  }

  Future<void> _openEditor(int index) async {
    if (index >= _imageList.length) return;

    setState(() {
      _isProcessing = true;
      _isEditorOpen = true;
    });

    try {
      final editedImage = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProImageEditor.memory(
            _imageList[index],
            callbacks: ProImageEditorCallbacks(
              onImageEditingComplete: (Uint8List? editedBytes) async {
                Navigator.of(context).pop(editedBytes);
                return; // Explicitly return void
              },
            ),
            configs: const ProImageEditorConfigs(
              designMode: ImageEditorDesignMode.material,
            ),
          ),
        ),
      );

      if (editedImage != null && mounted) {
        final compressedImage = await _compressImage(editedImage);
        setState(() => _imageList[index] = compressedImage);
      }
    } catch (e) {
      _showErrorSnackbar("Editor error: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _isEditorOpen = false;
          _initializeCamera();
        });
      }
    }
  }

  Future<void> _sendImages() async {
    if (_imageList.isEmpty || widget.onSend == null) return;

    setState(() => _isProcessing = true);

    try {
      final files = _imageList.asMap().entries.map((entry) {
        return FFUploadedFile(
          name:
              "image_${DateTime.now().millisecondsSinceEpoch}_${entry.key}.jpg",
          bytes: entry.value,
        );
      }).toList();

      final caption = _captionController.text.trim().isEmpty
          ? null
          : _captionController.text.trim();

      await widget.onSend!(files, caption, _blurhashes);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorSnackbar("Send error: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (_isProcessing) const Center(child: CircularProgressIndicator()),
            if (!_isProcessing && _imageList.isNotEmpty) ...[
              PageView.builder(
                controller: _pageController,
                itemCount: _imageList.length,
                onPageChanged: (index) =>
                    setState(() => _currentPageIndex = index),
                itemBuilder: (context, index) => InteractiveViewer(
                  child: Image.memory(_imageList[index], fit: BoxFit.contain),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.black.withOpacity(0.6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _openEditor(_currentPageIndex),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                _imageList[_currentPageIndex],
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const Icon(Icons.edit,
                                color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _captionController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Add a caption...',
                            hintStyle:
                                TextStyle(color: Colors.white.withOpacity(0.7)),
                            border: InputBorder.none,
                          ),
                          maxLines: 2,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.send,
                            color: widget.buttonsColor ?? Colors.blue),
                        onPressed: _sendImages,
                      ),
                    ],
                  ),
                ),
              ),
              if (_imageList.length > 1)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentPageIndex + 1}/${_imageList.length}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
            ],
            if (!_isProcessing && _imageList.isEmpty)
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.buttonsColor ?? Colors.blue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                  ),
                  onPressed: _openPicker,
                  child: Text(
                    "Select Photos",
                    style: TextStyle(
                        color: widget.buttonFontsColor ?? Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}