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

import 'package:any_link_preview/any_link_preview.dart';

class LinkPreview extends StatefulWidget {
  const LinkPreview({
    super.key,
    this.width,
    this.height,
    required this.link,
  });

  final double? width;
  final double? height;
  final String link;

  @override
  State<LinkPreview> createState() => _LinkPreviewState();
}

class _LinkPreviewState extends State<LinkPreview> {
  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 120,
      child: AnyLinkPreview(
        link: widget.link,
        displayDirection: UIDirection.uiDirectionHorizontal,
        showMultimedia: true,
        backgroundColor: isDark ? Colors.grey[850]! : Colors.grey[200]!,
        cache: const Duration(hours: 1),
        borderRadius: 12,
        removeElevation: false,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        titleStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : Colors.black,
        ),
        bodyStyle: TextStyle(
          fontSize: 12,
          color: isDark ? Colors.grey[400] : Colors.grey[800],
        ),
        bodyMaxLines: 2,
        bodyTextOverflow: TextOverflow.ellipsis,
        errorWidget: Container(
          color: isDark ? Colors.grey[900] : Colors.grey[300],
          child: Center(
            child: Text(
              'Failed to load preview',
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
            ),
          ),
        ),
        errorTitle: 'Link error',
        errorBody: 'Unable to load this link preview.',
        userAgent: 'WhatsApp/2.21.12.21 A',
        onTap: () {
          // Handle link tap or leave empty to disable
        },
      ),
    );
  }
}