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

import 'package:readmore/readmore.dart'; // Import the ReadMoreText package

class CustomReadMoreText extends StatefulWidget {
  const CustomReadMoreText({
    super.key,
    this.width,
    this.height,
    this.text,
    this.trimLines,
    this.clickableTextColor,
    this.trimCollapsedText,
    this.trimExpandedText,
    this.fontSize,
    this.textColor,
    this.fontWeightValue, // Pass fontWeight as double
  });

  final double? width;
  final double? height; // Optional initial height for editor use
  final String? text;
  final int? trimLines;
  final Color? clickableTextColor;
  final String? trimCollapsedText;
  final String? trimExpandedText;
  final double? fontSize;
  final Color? textColor;
  final double? fontWeightValue; // Use double to represent fontWeight

  @override
  State<CustomReadMoreText> createState() => _CustomReadMoreTextState();
}

class _CustomReadMoreTextState extends State<CustomReadMoreText> {
  FontWeight getFontWeight(double? value) {
    if (value == null) {
      return FontWeight.normal;
    }
    return FontWeight
        .values[(value / 100).round()]; // Convert double to FontWeight
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? double.infinity, // Set width to be flexible
      // Remove the height for dynamic resizing at runtime.
      child: ReadMoreText(
        widget.text ?? '',
        trimMode: TrimMode.Line,
        trimLines: widget.trimLines ?? 2,
        colorClickableText: widget.clickableTextColor ?? Colors.pink,
        trimCollapsedText: widget.trimCollapsedText ?? 'Read more',
        trimExpandedText: '\n' +
            (widget.trimExpandedText ??
                'Show less'), // Adds space before "Show less"
        style: TextStyle(
          fontSize: widget.fontSize ?? 16.0,
          color:
              widget.textColor ?? Theme.of(context).textTheme.bodyLarge?.color,
          fontWeight: getFontWeight(
              widget.fontWeightValue), // Convert double to FontWeight
        ),
        moreStyle: TextStyle(
          fontSize: widget.fontSize ?? 14.0,
          color: widget.clickableTextColor ?? Colors.pink,
        ),
        lessStyle: TextStyle(
          fontSize: widget.fontSize ?? 14.0,
          color: widget.clickableTextColor ?? Colors.pink,
        ),
        delimiter: '... ', // Space added before the ellipsis
      ),
    );
  }
}