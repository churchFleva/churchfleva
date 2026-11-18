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
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:image_editor_plus/options.dart' as o;
import 'package:wechat_camera_picker/wechat_camera_picker.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:blurhash_dart/blurhash_dart.dart';
import 'package:permission_handler/permission_handler.dart';

class EditImage2 extends StatefulWidget {
  const EditImage2({
    super.key,
    this.width,
    this.height,
    this.onSend,
    this.buttonsColor,
    this.buttonFontsColor,
    required this.maxImages,
    this.showCaptionField = true,
    this.editorAppBarColor,
    this.editorBottomBarColor,
    this.editorThemeColor,
    this.background,
    this.editIcon,
    this.sendIcon,
  });

  final double? width;
  final double? height;
  final Future Function(List<FFUploadedFile> images, String? caption,
      List<String>? blurhashes)? onSend;
  final Color? buttonsColor;
  final Color? buttonFontsColor;
  final int maxImages;
  final bool? showCaptionField;
  final Color? editorAppBarColor;
  final Color? editorBottomBarColor;
  final Color? editorThemeColor;
  final Color? background;
  final Widget? editIcon;
  final Widget? sendIcon;

  @override
  State<EditImage2> createState() => _EditImage2State();
}

class _EditImage2State extends State<EditImage2> with WidgetsBindingObserver {
  final List<Uint8List> _imageList = [];
  final List<String> _blurhashes = [];
  final TextEditingController _captionController = TextEditingController();

  bool _isProcessing = false;
  int _currentPageIndex = 0;
  final PageController _pageController = PageController();

  CameraController? _cameraController;
  bool _cameraInitialized = false;
  bool _isEditorOpen = false;
  bool _isWeakDevice = false;

  late Color _backgroundColor;
  late Color _barColor;
  late Color _textColor;
  late Color _iconColor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateThemeColors();
    _checkDevicePerformance().then((_) {
      _requestPermissions().then((_) {
        _initializeCamera();
        _openPicker();
      });
    });
  }

  void _setEditorTheme() {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    ImageEditor.theme = ThemeData(
      scaffoldBackgroundColor: widget.background ??
          widget.editorBottomBarColor ??
          (isDark ? Colors.grey[900]! : Colors.white),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: widget.editorThemeColor ?? _barColor,
        onPrimary: _textColor,
        secondary: widget.editorThemeColor ?? _barColor,
        onSecondary: _textColor,
        error: Colors.red,
        onError: Colors.white,
        background: widget.background ??
            widget.editorBottomBarColor ??
            (isDark ? Colors.grey[900]! : Colors.white),
        onBackground: _textColor,
        surface: widget.background ??
            widget.editorBottomBarColor ??
            (isDark ? Colors.grey[900]! : Colors.white),
        onSurface: _textColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: widget.editorAppBarColor ?? _barColor,
        iconTheme: IconThemeData(color: _iconColor),
        titleTextStyle: TextStyle(
          color: _textColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: widget.editorBottomBarColor ?? _barColor,
        selectedItemColor: widget.editorThemeColor ?? _iconColor,
        unselectedItemColor: _iconColor.withOpacity(0.6),
      ),
      iconTheme: IconThemeData(color: _iconColor),
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: _textColor),
      ),
    );
  }

  Future<void> _requestPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      final photosStatus = await Permission.photos.status;

      if (!cameraStatus.isGranted) {
        await Permission.camera.request();
      }
      if (!photosStatus.isGranted) {
        await Permission.photos.request();
      }

      // Only show error if permissions are permanently denied
      if (cameraStatus.isPermanentlyDenied ||
          photosStatus.isPermanentlyDenied) {
        if (mounted) {
          _showErrorSnackbar(
              "Camera and photo library permissions are required. Please enable them in settings");
        }
      }
    } catch (e) {
      debugPrint("Permission error: $e");
      if (mounted) {
        _showErrorSnackbar("Failed to check permissions");
      }
    }
  }

  void _updateThemeColors() {
    final brightness = Theme.of(context).brightness;
    _backgroundColor = widget.background ??
        (brightness == Brightness.dark ? Colors.black : Colors.white);
    _barColor = brightness == Brightness.dark
        ? Colors.grey[900]!
        : widget.buttonsColor ?? Colors.green[700]!;
    _textColor = brightness == Brightness.dark
        ? Colors.white
        : widget.buttonFontsColor ?? Colors.white;
    _iconColor = brightness == Brightness.dark
        ? Colors.white
        : widget.buttonFontsColor ?? Colors.white;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateThemeColors();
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
        _isWeakDevice =
            androidInfo.systemFeatures.contains('android.hardware.ram.low') ||
                androidInfo.model.toLowerCase().contains("a-series");
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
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
        color: _backgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_cameraController != null && _cameraInitialized)
              CameraPreview(_cameraController!)
            else
              Container(
                color: _backgroundColor,
                child: Center(
                  child: Icon(Icons.camera_alt, size: 42, color: _iconColor),
                ),
              ),
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  "Camera",
                  style: TextStyle(color: _textColor, fontSize: 12),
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
        width: _isWeakDevice ? 32 : 64,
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
      _setEditorTheme();

      final editedImage = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageEditor(
            image: _imageList[index],
            imagePickerOption: const o.ImagePickerOption(
              pickFromGallery: true,
              captureFromCamera: true,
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

  Widget _buildBottomBar() {
    return Container(
      color: _barColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: widget.editIcon ??
                      Icon(Icons.edit, color: _iconColor, size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (widget.showCaptionField ?? true) ...[
            Expanded(
              child: TextField(
                controller: _captionController,
                style: TextStyle(color: _textColor),
                decoration: InputDecoration(
                  hintText: 'Add a caption...',
                  hintStyle: TextStyle(color: _textColor.withOpacity(0.7)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  filled: true,
                  fillColor:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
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
              color: _barColor.withOpacity(0.8),
            ),
            child: IconButton(
              padding: const EdgeInsets.all(8),
              icon: widget.sendIcon ??
                  Icon(Icons.send, color: _iconColor, size: 28),
              onPressed: _sendImages,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            if (_isProcessing)
              Center(
                child: CircularProgressIndicator(color: _iconColor),
              ),
            if (!_isProcessing && _imageList.isNotEmpty) ...[
              PageView.builder(
                controller: _pageController,
                itemCount: _imageList.length,
                onPageChanged: (index) =>
                    setState(() => _currentPageIndex = index),
                itemBuilder: (context, index) => InteractiveViewer(
                  child: Image.memory(
                    _imageList[index],
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBottomBar(),
              ),
              if (_imageList.length > 1)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _barColor.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentPageIndex + 1}/${_imageList.length}',
                      style: TextStyle(color: _textColor),
                    ),
                  ),
                ),
            ],
            if (!_isProcessing && _imageList.isEmpty)
              Center(
                child: ElevatedButton(
                  onPressed: _openPicker,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _barColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Select Photos",
                    style: TextStyle(color: _textColor),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}