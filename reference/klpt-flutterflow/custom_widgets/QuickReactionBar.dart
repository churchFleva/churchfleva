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

import 'package:flutter_animate/flutter_animate.dart';

class QuickReactionBar extends StatefulWidget {
  const QuickReactionBar({
    super.key,
    this.width,
    this.height,
    required this.messageId,
    required this.onReactionSelected,
    required this.onMorePressed,
  });

  final double? width;
  final double? height;
  final String messageId;
  final Future Function(String emoji) onReactionSelected;
  final Future Function() onMorePressed;

  @override
  State<QuickReactionBar> createState() => _QuickReactionBarState();
}

class _QuickReactionBarState extends State<QuickReactionBar> {
  static const List<String> _allEmojis = [
    'ð',
    'â¤ï¸',
    'ð',
    'ð¥',
    'ð¥¹',
    'ð',
    'ð',
    'ð®',
    'ð',
    'ð¢',
    'ð¯',
    'ð¤¯',
    'ð'
  ];

  @override
  Widget build(BuildContext context) {
    final visibleEmojis = _allEmojis.take(6).toList();
    final screenWidth = MediaQuery.of(context).size.width;

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: screenWidth * 0.8, // Responsive width
          minWidth: 280, // Minimum width to ensure visibility
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: IntrinsicWidth(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Scrollable emojis container
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...visibleEmojis.map((emoji) => GestureDetector(
                            onTap: () async {
                              await widget.onReactionSelected(emoji);
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 24),
                              )
                                  .animate(
                                      onPlay: (controller) =>
                                          controller.forward(from: 0))
                                  .scale(
                                    duration: 200.ms,
                                    curve: Curves.easeOutBack,
                                    begin: const Offset(0.8, 0.8),
                                    end: const Offset(1, 1),
                                  ),
                            ),
                          )),
                    ],
                  ),
                ),
              ),

              // Always visible plus button
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: GestureDetector(
                  onTap: widget.onMorePressed,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.add,
                      size: 24,
                      color: Theme.of(context).iconTheme.color,
                    )
                        .animate(
                            onPlay: (controller) => controller.forward(from: 0))
                        .scale(
                          duration: 200.ms,
                          curve: Curves.easeOutBack,
                          begin: const Offset(0.8, 0.8),
                          end: const Offset(1, 1),
                        ),
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1, 1),
              duration: 300.ms,
              curve: Curves.easeOutBack,
            ),
      ),
    );
  }
}