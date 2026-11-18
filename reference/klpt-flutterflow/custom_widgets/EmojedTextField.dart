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

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

class EmojedTextField extends StatefulWidget {
  const EmojedTextField({
    super.key,
    this.width,
    this.height,
    this.onChangedAction,
    this.hintText,
    this.inputTextColor,
    this.hintTextColor,
    this.buttonIconColor,
    this.iconColor,
    this.dialogBackgroundColor,
    this.showSendButton,
    this.minLines,
    this.maxLines,
    this.maxLength,
    this.borderColor,
    this.containerBackgroundColor,
    this.textFieldFillColor,
    this.onSendAction,
    this.focusedBorderColor,
    this.padding,
  });

  final double? width;
  final double? height;
  final Future Function(String? text)? onChangedAction;
  final String? hintText;
  final Color? inputTextColor;
  final Color? hintTextColor;
  final Color? buttonIconColor;
  final Color? iconColor;
  final Color? dialogBackgroundColor;
  final bool? showSendButton;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final Color? borderColor;
  final Color? containerBackgroundColor;
  final Color? textFieldFillColor;
  final Future Function(String? text)? onSendAction;
  final Color? focusedBorderColor;
  final double? padding;

  @override
  State<EmojedTextField> createState() => _EmojedTextFieldState();
}

class _EmojedTextFieldState extends State<EmojedTextField> {
  final TextEditingController _controller = TextEditingController();
  bool _emojiShowing = false;
  FocusNode _focusNode = FocusNode();

  void _toggleEmojiPicker() {
    setState(() {
      _emojiShowing = !_emojiShowing;
      if (_emojiShowing) {
        _focusNode.unfocus(); // Hide keyboard when opening emoji picker
      } else {
        _focusNode.requestFocus(); // Show keyboard when closing emoji picker
      }
    });
  }

  Future<void> _handleSend() async {
    if (widget.onSendAction != null) {
      try {
        await widget.onSendAction!(_controller.text);
        _controller.clear();
      } catch (e) {
        debugPrint('Error in onSendAction: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? double.infinity,
      padding: EdgeInsets.all(widget.padding ?? 8.0),
      color: widget.containerBackgroundColor ?? Colors.white,
      child: Column(
        children: [
          IntrinsicHeight(
            // Ensures alignment of text field and emoji button
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: _toggleEmojiPicker,
                  icon: Icon(
                    Icons.emoji_emotions,
                    color: widget.iconColor ?? Colors.black,
                  ),
                  tooltip: 'Open emoji picker',
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    minLines: widget.minLines ?? 1,
                    maxLines: widget.maxLines ?? 5,
                    maxLength: widget.maxLength,
                    style: TextStyle(
                      color: widget.inputTextColor ?? Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.hintText ?? 'Type a message',
                      hintStyle: TextStyle(
                        color: widget.hintTextColor ?? Colors.grey,
                      ),
                      filled: true,
                      fillColor: widget.textFieldFillColor ?? Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                          vertical: 10.0, horizontal: 16.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        borderSide: BorderSide(
                          color: widget.borderColor ?? Colors.grey,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        borderSide: BorderSide(
                          color: widget.focusedBorderColor ?? Colors.blue,
                        ),
                      ),
                    ),
                    onChanged: (text) async {
                      if (widget.onChangedAction != null) {
                        try {
                          await widget.onChangedAction!(text);
                        } catch (e) {
                          debugPrint('Error in onChangedAction: $e');
                        }
                      }
                    },
                  ),
                ),
                if (widget.showSendButton ?? false)
                  IconButton(
                    onPressed: _handleSend,
                    icon: Icon(
                      Icons.send,
                      color: widget.buttonIconColor ?? Colors.black,
                    ),
                    tooltip: 'Send message',
                  ),
              ],
            ),
          ),
          if (_emojiShowing)
            SizedBox(
              height: 250,
              child: EmojiPicker(
                onEmojiSelected: (category, emoji) {
                  _controller.text += emoji.emoji;
                  _controller.selection = TextSelection.fromPosition(
                      TextPosition(offset: _controller.text.length));

                  if (widget.onChangedAction != null) {
                    widget.onChangedAction!(_controller.text);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}