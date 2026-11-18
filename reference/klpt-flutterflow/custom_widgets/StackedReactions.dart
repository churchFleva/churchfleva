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

class StackedReactions extends StatefulWidget {
  const StackedReactions({
    super.key,
    this.width,
    this.height,
    required this.reactions,
    this.onTap,
    this.onLongPress,
    this.isRTL = false,
    this.size = 20.0,
    this.stackedOffset = 10.0,
    this.displayCount = 4,
    this.backgroundColor,
    this.elevation = 2.0,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  final double? width;
  final double? height;
  final List<String> reactions;
  final Future Function()? onTap; // <-- FlutterFlow-friendly
  final Future Function()? onLongPress; // <-- FlutterFlow-friendly
  final bool isRTL;
  final double size;
  final double stackedOffset;
  final int displayCount;
  final Color? backgroundColor;
  final double elevation;
  final Duration animationDuration;

  @override
  State<StackedReactions> createState() => _StackedReactionsState();
}

class _StackedReactionsState extends State<StackedReactions>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;
  late List<AnimationController> _emojiControllers;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _emojiControllers = List.generate(
      widget.reactions.length,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var controller in _emojiControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleStackTap() async {
    await widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = widget.backgroundColor ?? theme.cardColor;
    final allReactions = widget.reactions;
    final visibleReactions = allReactions.take(widget.displayCount).toList();
    final overflowCount = allReactions.length - widget.displayCount;
    final showOverflow = overflowCount > 0;
    final totalVisible = visibleReactions.length + (showOverflow ? 1 : 0);

    return GestureDetector(
      onTap: _handleStackTap,
      onLongPress: () => widget.onLongPress?.call(),
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Opacity(
            opacity: _animationController.value,
            child: Transform.scale(
              scale: 0.9 + (_animationController.value * 0.1),
              child: SizedBox(
                width: widget.width ??
                    (totalVisible * (widget.size - widget.stackedOffset)) +
                        widget.stackedOffset,
                height: widget.height ?? widget.size,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    for (int i = 0; i < visibleReactions.length; i++)
                      Positioned(
                        left: widget.isRTL
                            ? null
                            : i * (widget.size - widget.stackedOffset),
                        right: widget.isRTL
                            ? i * (widget.size - widget.stackedOffset)
                            : null,
                        child: Container(
                          width: widget.size,
                          height: widget.size,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bgColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: widget.elevation,
                                spreadRadius: widget.elevation / 2,
                              )
                            ],
                          ),
                          child: Text(
                            visibleReactions[i],
                            style: TextStyle(fontSize: widget.size * 0.7),
                          ),
                        )
                            .animate(controller: _emojiControllers[i])
                            .fadeIn(duration: 250.ms)
                            .scale(duration: 250.ms),
                      ),
                    if (showOverflow)
                      Positioned(
                        left: widget.isRTL
                            ? null
                            : visibleReactions.length *
                                (widget.size - widget.stackedOffset),
                        right: widget.isRTL
                            ? visibleReactions.length *
                                (widget.size - widget.stackedOffset)
                            : null,
                        child: Container(
                          width: widget.size,
                          height: widget.size,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceVariant,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: widget.elevation,
                                spreadRadius: widget.elevation / 2,
                              )
                            ],
                          ),
                          child: Text(
                            '+$overflowCount',
                            style: TextStyle(
                              fontSize: widget.size * 0.5,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 250.ms)
                            .scale(duration: 250.ms),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}