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

class TextEditor extends StatefulWidget {
  const TextEditor({
    super.key,
    this.width,
    this.height,
    required this.onEditCompleted,
    this.maxLines,
    this.maxCharacters,
    this.initialText,
    this.initialColor,
  });

  final double? width;
  final double? height;
  final Future Function(StyledTextStruct editedText) onEditCompleted;
  final int? maxLines;
  final int? maxCharacters;
  final String? initialText;
  final Color? initialColor;

  @override
  State<TextEditor> createState() => _TextEditorState();
}

class _TextEditorState extends State<TextEditor> {
  late TextEditingController _controller;
  late String _currentFont;
  late Color _currentBg;
  bool _showFontPicker = false;
  bool _showColorPicker = false;
  bool _hasTyped = false;

  final List<String> _fonts = const [
    'Roboto',
    'Open Sans',
    'Lato',
    'Montserrat',
    'Poppins',
    'Dancing Script',
    'Pacifico',
  ];

  final List<Color> _backgroundColors = const [
    Color(0xFF001F3F),
    Color(0xFF2C3E50),
    Color(0xFF34495E),
    Color(0xFF16A085),
    Color(0xFF27AE60),
    Color(0xFF2980B9),
    Color(0xFF8E44AD),
    Color(0xFFF39C12),
    Color(0xFFD35400),
    Color(0xFFC0392B),
    Color(0xFF7F8C8D),
  ];

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText ?? '');
    _controller.addListener(() {
      setState(() => _hasTyped = _controller.text.trim().isNotEmpty);
    });
    _currentFont = 'Roboto';
    _currentBg = widget.initialColor ?? const Color(0xFF001F3F);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectFont(int index) {
    setState(() {
      _currentFont = _fonts[index];
      // Do not close picker immediately (WhatsApp behavior)
    });
  }

  void _selectBackground(int index) {
    setState(() {
      _currentBg = _backgroundColors[index];
      // Stay open until switching mode
    });
  }

  Future<void> _completeEditing() async {
    final editedText = StyledTextStruct(
      text: _controller.text,
      fontFamily: _currentFont,
      backgroundColor: _colorToHex(_currentBg),
      textColor: _colorToHex(
        _currentBg.computeLuminance() < 0.5 ? Colors.white : Colors.black,
      ),
    );
    await widget.onEditCompleted(editedText);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkBackground = _currentBg.computeLuminance() < 0.5;
    final textColor = isDarkBackground ? Colors.white : Colors.black;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Scaffold(
        backgroundColor: _currentBg,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // Top toolbar
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.close, color: textColor),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Row(
                          children: [
                            // T button
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showFontPicker = true;
                                  _showColorPicker = false;
                                });
                              },
                              child: CircleAvatar(
                                backgroundColor: Colors.black26,
                                child: Text(
                                  'T',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Color button
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showColorPicker = true;
                                  _showFontPicker = false;
                                });
                              },
                              child: CircleAvatar(
                                backgroundColor: Colors.black26,
                                child: Icon(Icons.palette, color: textColor),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Done text
                            if (_hasTyped)
                              GestureDetector(
                                onTap: _completeEditing,
                                child: Text(
                                  'Done',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Text field
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          controller: _controller,
                          textAlign: TextAlign.center,
                          maxLines: widget.maxLines,
                          maxLength: widget.maxCharacters,
                          style: TextStyle(
                            fontFamily: _currentFont,
                            fontSize: 32,
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Type something...',
                            hintStyle:
                                TextStyle(color: textColor.withOpacity(0.7)),
                            counterStyle:
                                TextStyle(color: textColor.withOpacity(0.5)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Font picker
              if (_showFontPicker)
                Positioned(
                  bottom: 80,
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _fonts.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => _selectFont(index),
                          child: Container(
                            width: 60,
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentFont == _fonts[index]
                                  ? Colors.white24
                                  : Colors.transparent,
                            ),
                            child: Center(
                              child: Text(
                                'Aa',
                                style: TextStyle(
                                  fontFamily: _fonts[index],
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

              // Color picker
              if (_showColorPicker)
                Positioned(
                  bottom: 80,
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _backgroundColors.length,
                      itemBuilder: (context, index) {
                        final color = _backgroundColors[index];
                        final isSelected = _currentBg == color;
                        return GestureDetector(
                          onTap: () => _selectBackground(index),
                          child: Container(
                            width: 60,
                            height: 60,
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                            ),
                            child: isSelected
                                ? Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}