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
import 'dart:io';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:wave/wave.dart';

class Sound extends StatefulWidget {
  const Sound({
    super.key,
    this.width,
    this.height,
    this.fromURI,
    this.whenFinished,
    this.onEndRecording,
  });

  final double? width;
  final double? height;
  final String? fromURI;
  final Future Function()? whenFinished;
  final Future Function(String? filePath, FFUploadedFile? recordedFile)?
      onEndRecording;

  @override
  State<Sound> createState() => _SoundState();
}

class _SoundState extends State<Sound> {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final FlutterSoundPlayer _player = FlutterSoundPlayer();
  bool _isRecording = false;
  bool _isPlaying = false;
  String? _filePath;

  @override
  void initState() {
    super.initState();
    _initRecorder();
    _initPlayer();
  }

  Future<void> _initRecorder() async {
    await _recorder.openRecorder();
  }

  Future<void> _initPlayer() async {
    await _player.openPlayer();
  }

  Future<void> _startRecording() async {
    final dir = await getApplicationDocumentsDirectory();
    _filePath = '${dir.path}/audio_recording.aac';

    await _recorder.startRecorder(
      toFile: _filePath,
      codec: Codec.aacADTS,
    );

    setState(() {
      _isRecording = true;
    });
  }

  Future<void> _stopRecording() async {
    final filePath = await _recorder.stopRecorder();
    setState(() {
      _isRecording = false;
    });

    if (filePath != null) {
      final file = File(filePath);
      final fileBytes = await file.readAsBytes();
      final fileName = filePath.split('/').last;

      final ffUploadedFile = FFUploadedFile(
        name: fileName,
        bytes: fileBytes,
      );

      if (widget.onEndRecording != null) {
        await widget.onEndRecording!(filePath, ffUploadedFile);
      }
    }
  }

  Future<void> _playRecording() async {
    if (_filePath == null) return;

    await _player.startPlayer(
      fromURI: _filePath,
      codec: Codec.aacADTS,
      whenFinished: () => setState(() => _isPlaying = false),
    );

    setState(() {
      _isPlaying = true;
    });
  }

  Future<void> _stopPlayback() async {
    await _player.stopPlayer();
    setState(() {
      _isPlaying = false;
    });
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    _player.closePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? 300,
      height: widget.height ?? 200,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).primaryBackground,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedOpacity(
            opacity: _isRecording ? 1.0 : 0.5,
            duration: 500.ms,
            child: WaveWidget(
              config: CustomConfig(
                gradients: [
                  [Colors.blue, Colors.lightBlueAccent],
                  [Colors.purple, Colors.purpleAccent],
                ],
                durations: [35000, 19440],
                heightPercentages: [0.20, 0.23],
              ),
              size: Size(widget.width ?? 300, 100),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isRecording ? _stopRecording : _startRecording,
            child: Text(_isRecording ? 'Stop Recording' : 'Start Recording'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _isPlaying ? _stopPlayback : _playRecording,
            child: Text(_isPlaying ? 'Stop Playback' : 'Play Recording'),
          ),
        ],
      ).animate().fadeIn(duration: 300.ms).slideY(begin: 1, end: 0),
    );
  }
}