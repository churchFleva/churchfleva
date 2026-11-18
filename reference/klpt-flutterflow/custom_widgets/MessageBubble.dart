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

import 'package:cached_network_image/cached_network_image.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';
import 'package:any_link_preview/any_link_preview.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:open_filex/open_filex.dart';
import 'package:readmore/readmore.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:pro_video_editor/pro_video_editor.dart';
import 'dart:typed_data';

class MessageBubble extends StatefulWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.timestamp,
    required this.isSentByMe,
    required this.messageType,
    required this.messageId,
    this.senderName,
    this.showSenderName = false,
    this.senderAvatar,
    this.caption,
    this.status = 'delivered',
    this.replyToMessageType,
    this.replyToMessageContent,
    this.replyToSenderName,
    this.reactions = const [],
    this.onReply,
    this.onReact,
    this.onTap,
    this.onLongPress,
    this.onReactionTap,
    this.onCopy,
    this.onDelete,
    this.widthFactor = 0.75,
    this.showStatus = true,
    this.showAvatar = true,
    this.isSelected = false,
    this.duration,
    this.fileName,
    this.fileSize,
    this.primaryColor,
    this.blurHash,
    this.thumbnailUrl,
    this.progress,
    this.width,
    this.height,
    this.isHighlighted = false,
    // Story reply specific fields
    this.storyType,
    this.storyContent,
    this.storyCaption,
    this.storyBackgroundColorHex,
    this.storyId,
    this.onStoryTap,
  });

  final String message;
  final String timestamp;
  final bool isSentByMe;
  final String messageType;
  final String messageId;
  final String? senderName;
  final bool showSenderName;
  final String? senderAvatar;
  final String? caption;
  final String status;
  final String? replyToMessageType;
  final String? replyToMessageContent;
  final String? replyToSenderName;
  final List<String> reactions;
  final Future<dynamic> Function()? onReply;
  final Future<dynamic> Function(String emoji)? onReact;
  final Future<dynamic> Function()? onTap;
  final Future<dynamic> Function()? onLongPress;
  final Future<dynamic> Function()? onReactionTap;
  final Future<dynamic> Function()? onCopy;
  final Future<dynamic> Function()? onDelete;
  final double widthFactor;
  final bool showStatus;
  final bool showAvatar;
  final bool isSelected;
  final int? duration;
  final String? fileName;
  final String? fileSize;
  final Color? primaryColor;
  final String? blurHash;
  final String? thumbnailUrl;
  final double? progress;
  final double? width;
  final double? height;
  final bool isHighlighted;
  // Story reply specific fields
  final String? storyType;
  final String? storyContent;
  final String? storyCaption;
  final String? storyBackgroundColorHex;
  final String? storyId;
  final Future<dynamic> Function(String storyId)? onStoryTap;

  @override
  State<MessageBubble> createState() => MessageBubbleState();
}

class MessageBubbleState extends State<MessageBubble> {
  double _dragOffset = 0;
  bool _callbackTriggered = false;
  final double _swipeThreshold = 60;
  bool _showReplyAnimation = false;
  bool _showSwipeIndicator = false;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bubbleColor = widget.isSentByMe
        ? (widget.primaryColor ?? theme.primaryColor)
            .withOpacity(isDark ? 0.2 : 0.1)
        : (isDark ? theme.cardColor : Colors.white);

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (!widget.isSelected) {
          setState(() {
            _dragOffset += details.delta.dx;
            _dragOffset = _dragOffset.clamp(-_swipeThreshold, _swipeThreshold);

            if (_dragOffset.abs() > _swipeThreshold / 2 &&
                !_callbackTriggered) {
              _callbackTriggered = true;
              _showSwipeIndicator = true;
              _triggerReplyAnimation();
            } else if (_dragOffset.abs() < _swipeThreshold / 2) {
              _callbackTriggered = false;
              _showSwipeIndicator = false;
            }
          });
        }
      },
      onHorizontalDragEnd: (details) {
        if (!widget.isSelected) {
          if (_dragOffset.abs() > _swipeThreshold / 2) {
            widget.onReply?.call();
          }
          setState(() {
            _dragOffset = 0;
            _showSwipeIndicator = false;
          });
        }
      },
      child: Transform.translate(
        offset: Offset(_dragOffset, 0),
        child: GestureDetector(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          behavior: HitTestBehavior.opaque,
          child: Hero(
            tag: widget.messageId,
            child: Container(
              margin: EdgeInsets.fromLTRB(
                  8, 4, 8, widget.reactions.isNotEmpty ? 32 : 4),
              child: Align(
                alignment: widget.isSentByMe
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth:
                        MediaQuery.of(context).size.width * widget.widthFactor,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: widget.isSelected
                              ? bubbleColor.withOpacity(0.6)
                              : bubbleColor,
                          borderRadius: _getBorderRadius(),
                          border: widget.isSelected
                              ? Border.all(
                                  color:
                                      widget.primaryColor ?? theme.primaryColor,
                                  width: 2,
                                )
                              : null,
                          boxShadow: [
                            if (!widget.isSelected)
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.replyToMessageType != null &&
                                widget.replyToMessageContent != null)
                              _buildReplyPreview(isDark, theme),
                            _buildMessageContent(theme),
                            if (widget.caption != null &&
                                widget.caption!.isNotEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 4, 12, 8),
                                child: Text(
                                  widget.caption!,
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black.withOpacity(0.8),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.only(
                                right: 12,
                                left: 12,
                                bottom: 4,
                                top: widget.reactions.isNotEmpty ? 8 : 0,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: widget.isSentByMe
                                    ? MainAxisAlignment.end
                                    : MainAxisAlignment.start,
                                children: [
                                  if (!widget.isSentByMe)
                                    const SizedBox(width: 32),
                                  Text(
                                    widget.timestamp,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                  if (widget.isSentByMe &&
                                      widget.showStatus) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      widget.status == 'read'
                                          ? Icons.done_all
                                          : Icons.done,
                                      size: 16,
                                      color: widget.status == 'read'
                                          ? Colors.blue
                                          : isDark
                                              ? Colors.white70
                                              : Colors.black54,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.reactions.isNotEmpty)
                        Positioned(
                          bottom: -20,
                          right: widget.isSentByMe ? 4 : null,
                          left: widget.isSentByMe ? null : 4,
                          child: GestureDetector(
                            onTap: widget.onReactionTap,
                            child: StackedReactions(
                              reactions: widget.reactions,
                              size: 24,
                              stackedOffset: 10,
                              isRTL: widget.isSentByMe,
                              onTap: widget.onReactionTap,
                            ),
                          ),
                        ),
                      if (widget.isSelected)
                        Positioned(
                          top: 0,
                          right: widget.isSentByMe ? -8 : null,
                          left: widget.isSentByMe ? null : -8,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: widget.primaryColor ?? theme.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      if (_showReplyAnimation || _showSwipeIndicator)
                        Positioned(
                          top: 0,
                          bottom: 0,
                          right: widget.isSentByMe ? -30 : null,
                          left: widget.isSentByMe ? null : -30,
                          child: Center(
                            child: Icon(
                              Icons.reply,
                              color: widget.primaryColor ?? theme.primaryColor,
                              size: 24,
                            ).animate(
                              effects: _showReplyAnimation
                                  ? [
                                      ScaleEffect(
                                        begin: const Offset(0.8, 0.8),
                                        end: const Offset(1.2, 1.2),
                                        duration: 300.ms,
                                      ),
                                      ScaleEffect(
                                        begin: const Offset(1.2, 1.2),
                                        end: const Offset(1.0, 1.0),
                                        duration: 300.ms,
                                      ),
                                    ]
                                  : [],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(ThemeData theme) {
    switch (widget.messageType) {
      case 'text':
        return _TextMessageContent(
          text: widget.message,
          isSentByMe: widget.isSentByMe,
          theme: theme,
        );
      case 'image':
        return _ImageMessageContent(
          imageUrl: widget.message,
          isSentByMe: widget.isSentByMe,
          caption: widget.caption,
          theme: theme,
          blurHash: widget.blurHash,
          thumbnailUrl: widget.thumbnailUrl,
          progress: widget.progress,
        );
      case 'video':
        return _VideoMessageContent(
          videoUrl: widget.message,
          isSentByMe: widget.isSentByMe,
          caption: widget.caption,
          duration: widget.duration,
          theme: theme,
          blurHash: widget.blurHash,
          thumbnailUrl: widget.thumbnailUrl,
          progress: widget.progress,
        );
      case 'audio':
        return _AudioMessageContent(
          audioUrl: widget.message,
          fileName: widget.fileName ?? 'Audio File',
          fileSize: widget.fileSize,
          duration: widget.duration,
          isSentByMe: widget.isSentByMe,
          theme: theme,
          progress: widget.progress,
        );
      case 'voice':
        return _VoiceMessageContent(
          audioUrl: widget.message,
          isSentByMe: widget.isSentByMe,
          senderAvatar: widget.isSentByMe ? null : widget.senderAvatar,
          duration: widget.duration,
          theme: theme,
          progress: widget.progress,
        );
      case 'document':
        return _DocumentMessageContent(
          documentUrl: widget.message,
          fileName: widget.fileName ?? 'Document',
          fileSize: widget.fileSize,
          theme: theme,
          progress: widget.progress,
        );
      case 'storyReply':
        if (widget.storyType == null || widget.storyContent == null) {
          return const SizedBox.shrink();
        }
        return UnifiedStoryReply(
          storyType: widget.storyType!,
          storyContent: widget.storyContent!,
          storyCaption: widget.storyCaption,
          senderName: widget.senderName ?? 'Unknown',
          storyBackgroundColor: widget.storyBackgroundColorHex != null
              ? Color(int.parse(widget.storyBackgroundColorHex!))
              : null,
          isSentByMe: widget.isSentByMe,
          duration: widget.duration,
          replyText: widget.message,
          isPreviewOnly: false,
          storyId: widget.storyId ?? widget.messageId,
          onTap: widget.onStoryTap,
        );
      default:
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            widget.message,
            style: TextStyle(
              color: theme.brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
          ),
        );
    }
  }

  Widget _buildReplyPreview(bool isDark, ThemeData theme) {
    final bgColor = isDark ? Colors.grey[800] : Colors.grey[200];
    final stripColor = widget.primaryColor ?? theme.primaryColor;

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 40,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: stripColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.replyToSenderName ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                _buildReplyPreviewContent(theme),
              ],
            ),
          ),
          if (widget.replyToMessageType == 'image' ||
              widget.replyToMessageType == 'video')
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                image: widget.replyToMessageType == 'image'
                    ? DecorationImage(
                        image: NetworkImage(widget.replyToMessageContent!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: widget.replyToMessageType == 'video'
                  ? Icon(
                      Icons.play_arrow,
                      size: 20,
                      color: theme.iconTheme.color,
                    )
                  : null,
            ),
        ],
      ),
    );
  }

  Widget _buildReplyPreviewContent(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    switch (widget.replyToMessageType) {
      case 'text':
        return Text(
          widget.replyToMessageContent ?? '',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      case 'image':
        return Row(
          children: [
            Icon(
              Icons.image,
              size: 16,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            const SizedBox(width: 4),
            Text(
              'Photo',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        );
      case 'video':
        return Row(
          children: [
            Icon(
              Icons.videocam,
              size: 16,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            const SizedBox(width: 4),
            Text(
              'Video',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        );
      case 'voice':
      case 'audio':
        return Row(
          children: [
            Icon(
              Icons.mic,
              size: 16,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            const SizedBox(width: 4),
            Text(
              widget.replyToMessageType == 'voice' ? 'Voice Message' : 'Audio',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            if (widget.duration != null) ...[
              const SizedBox(width: 4),
              Text(
                _formatDuration(Duration(seconds: widget.duration!)),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ],
        );
      case 'document':
        return Row(
          children: [
            Icon(
              Icons.insert_drive_file,
              size: 16,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            const SizedBox(width: 4),
            Text(
              'Document',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        );
      default:
        return Text(
          widget.replyToMessageContent ?? '',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
    }
  }

  BorderRadius _getBorderRadius() {
    return BorderRadius.only(
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
      bottomLeft: widget.isSentByMe
          ? const Radius.circular(12)
          : const Radius.circular(0),
      bottomRight: widget.isSentByMe
          ? const Radius.circular(0)
          : const Radius.circular(12),
    );
  }

  void _triggerReplyAnimation() {
    setState(() => _showReplyAnimation = true);
    Future.delayed(300.ms, () {
      if (mounted) setState(() => _showReplyAnimation = false);
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes);
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

class UnifiedStoryReply extends StatelessWidget {
  const UnifiedStoryReply({
    super.key,
    required this.storyType,
    required this.storyContent,
    this.storyCaption,
    required this.senderName,
    required this.isSentByMe,
    this.storyBackgroundColor,
    this.duration,
    this.replyText,
    this.isPreviewOnly = false,
    required this.storyId,
    this.onTap,
  });

  final String storyType;
  final String storyContent;
  final String? storyCaption;
  final String senderName;
  final bool isSentByMe;
  final Color? storyBackgroundColor;
  final int? duration;
  final String? replyText;
  final bool isPreviewOnly;
  final String storyId;
  final Function(String storyId)? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final subtitleColor = isDark ? Colors.white70 : Colors.black54;

    return GestureDetector(
      onTap: () => onTap?.call(storyId),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: _getContentHeight(storyType, storyContent),
                    decoration: BoxDecoration(
                      color: _getStatusColor(
                          theme, storyType, storyBackgroundColor),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSentByMe ? 'Your status' : "$senderName's status",
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (storyType == 'voice' || storyType == 'audio')
                            _buildAudioPreview(
                                theme, subtitleColor, isDark, storyType)
                          else if (storyType == 'text' &&
                              _isPureUrl(storyContent))
                            _buildLinkPreview(context, subtitleColor)
                          else
                            _buildDefaultPreview(subtitleColor, storyType,
                                storyContent, storyCaption),
                          if (duration != null && duration! > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _formatDuration(duration!),
                                style: TextStyle(
                                  color: subtitleColor,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  _buildThumbnail(isDark, storyType, storyContent),
                ],
              ),
            ),
            if (!isPreviewOnly && replyText != null && replyText!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 8),
                child: Text(
                  replyText!,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioPreview(
      ThemeData theme, Color subtitleColor, bool isDark, String type) {
    final progressColor = isSentByMe ? theme.primaryColor : subtitleColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  type == 'voice' ? Icons.mic : Icons.music_note,
                  size: 18,
                  color: subtitleColor,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == 'voice' ? 'Voice message' : 'Audio',
                  style: TextStyle(
                    color: subtitleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDuration(duration ?? 0),
                  style: TextStyle(
                    color: subtitleColor.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: 0.7, // Replace with actual progress
          backgroundColor: isDark ? Colors.grey[700] : Colors.grey[300],
          color: progressColor,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
      ],
    );
  }

  Widget _buildLinkPreview(BuildContext context, Color subtitleColor) {
    return AnyLinkPreview(
      link: storyContent,
      displayDirection: UIDirection.uiDirectionHorizontal,
      backgroundColor: Colors.transparent,
      titleStyle: TextStyle(
        color: subtitleColor,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
      bodyStyle: TextStyle(
        color: subtitleColor.withOpacity(0.8),
        fontSize: 12,
      ),
      borderRadius: 0,
      removeElevation: true,
      cache: const Duration(hours: 24),
      errorWidget: Container(
        padding: const EdgeInsets.all(4),
        child: Text(
          'Loading link preview...',
          style: TextStyle(
            color: subtitleColor,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultPreview(
      Color subtitleColor, String type, String content, String? caption) {
    final icon = _getPreviewIcon(type);
    final previewText = _getStatusPreview(type, content, caption);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: subtitleColor),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Text(
            previewText,
            style: TextStyle(
              color: subtitleColor,
              fontSize: 13,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnail(bool isDark, String type, String content) {
    const size = 60.0;
    final borderRadius = BorderRadius.circular(8);

    switch (type) {
      case 'image':
        return _buildImageThumbnail(size, borderRadius, isDark, content);
      case 'video':
        return _buildVideoThumbnail(size, borderRadius, isDark, content);
      case 'voice':
      case 'audio':
        return _buildAudioThumbnail(size, borderRadius, isDark, type);
      default:
        return const SizedBox(width: size, height: size);
    }
  }

  Widget _buildImageThumbnail(
      double size, BorderRadius borderRadius, bool isDark, String url) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: CachedNetworkImage(
          imageUrl: url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (context, url) => _buildThumbnailPlaceholder(isDark),
          errorWidget: (context, url, error) =>
              _buildThumbnailError(isDark, 'image'),
        ),
      ),
    );
  }

  Widget _buildVideoThumbnail(
      double size, BorderRadius borderRadius, bool isDark, String url) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: borderRadius,
            child: CachedNetworkImage(
              imageUrl: url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholder: (context, url) => _buildThumbnailPlaceholder(isDark),
              errorWidget: (context, url, error) =>
                  _buildThumbnailError(isDark, 'video'),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: borderRadius,
              ),
              child: const Center(
                child: Icon(
                  Icons.play_circle_fill,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioThumbnail(
      double size, BorderRadius borderRadius, bool isDark, String type) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[700] : Colors.grey[200],
          borderRadius: borderRadius,
        ),
        child: Center(
          child: Icon(
            type == 'voice' ? Icons.mic : Icons.music_note,
            size: 28,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailPlaceholder(bool isDark) {
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        color: Colors.grey,
      ),
    );
  }

  Widget _buildThumbnailError(bool isDark, String type) {
    return Container(
      color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      child: Center(
        child: Icon(
          type == 'video' ? Icons.videocam_off : Icons.broken_image,
          size: 24,
          color: isDark ? Colors.white70 : Colors.black54,
        ),
      ),
    );
  }

  double _getContentHeight(String type, String content) {
    if (type == 'text' && _isPureUrl(content)) return 100;
    if (type == 'voice' || type == 'audio') return 80;
    return 72;
  }

  Color _getStatusColor(ThemeData theme, String type, Color? bgColor) {
    if (type == 'text' && bgColor != null) {
      return bgColor;
    }
    return theme.primaryColor;
  }

  IconData? _getPreviewIcon(String type) {
    switch (type) {
      case 'image':
        return Icons.photo;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      case 'voice':
        return Icons.mic;
      default:
        return null;
    }
  }

  String _getStatusPreview(String type, String content, String? caption) {
    switch (type) {
      case 'image':
        return caption?.isNotEmpty == true ? caption! : 'Photo';
      case 'video':
        return caption?.isNotEmpty == true ? caption! : 'Video';
      case 'audio':
        return caption?.isNotEmpty == true ? caption! : 'Audio message';
      case 'voice':
        return caption?.isNotEmpty == true ? caption! : 'Voice message';
      case 'text':
        return content.length > 30 ? '${content.substring(0, 30)}...' : content;
      default:
        return 'Status';
    }
  }

  bool _isPureUrl(String text) {
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
      caseSensitive: false,
    );
    return urlRegex.hasMatch(text.trim()) && text.trim() == text;
  }

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '0:00';
    final minutes = (seconds ~/ 60).toString().padLeft(1, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }
}

class _TextMessageContent extends StatelessWidget {
  const _TextMessageContent({
    required this.text,
    required this.isSentByMe,
    required this.theme,
  });

  final String text;
  final bool isSentByMe;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final linkColor = isSentByMe
        ? (isDark ? Colors.lightBlue[200] : Colors.blue)
        : (isDark ? Colors.lightBlue[200] : Colors.blue);

    final urlRegex = RegExp(
      r'(?:(?:https?|ftp):\/\/)?[\w/\-?=%.]+\.[\w/\-?=%.]+',
      caseSensitive: false,
    );
    final urlMatch = urlRegex.firstMatch(text);
    final url = urlMatch?.group(0);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReadMoreText(
            text,
            trimLines: 3,
            colorClickableText: linkColor,
            trimMode: TrimMode.Line,
            trimCollapsedText: 'Show more',
            trimExpandedText: 'Show less',
            style: TextStyle(color: textColor),
            moreStyle: TextStyle(color: linkColor),
            lessStyle: TextStyle(color: linkColor),
          ),
          if (url != null && AnyLinkPreview.isValidLink(url)) ...[
            const SizedBox(height: 8),
            AnyLinkPreview(
              link: url,
              displayDirection: UIDirection.uiDirectionHorizontal,
              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
              titleStyle: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
              bodyStyle: TextStyle(
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              borderRadius: 8,
              removeElevation: true,
              cache: const Duration(hours: 24),
              errorWidget: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Loading link preview...',
                  style: TextStyle(color: textColor),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ImageMessageContent extends StatelessWidget {
  const _ImageMessageContent({
    required this.imageUrl,
    required this.isSentByMe,
    this.caption,
    required this.theme,
    this.blurHash,
    this.thumbnailUrl,
    this.progress,
  });

  final String imageUrl;
  final bool isSentByMe;
  final String? caption;
  final ThemeData theme;
  final String? blurHash;
  final String? thumbnailUrl;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final maxWidth = MediaQuery.of(context).size.width * 0.65;
    final bubbleColor = isSentByMe
        ? (isDark ? const Color(0xFF005D4B) : const Color(0xFFDCF8C6))
        : (isDark ? const Color(0xFF202C33) : Colors.white);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _openFullScreen(context),
          child: Hero(
            tag: imageUrl,
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      if (blurHash != null)
                        SizedBox(
                          width: maxWidth,
                          height: maxWidth * 0.75,
                          child: BlurHash(
                            hash: blurHash!,
                            imageFit: BoxFit.cover,
                          ),
                        ),
                      if (thumbnailUrl != null)
                        CachedNetworkImage(
                          imageUrl: thumbnailUrl!,
                          fit: BoxFit.cover,
                          width: maxWidth,
                          height: maxWidth * 0.75,
                          placeholder: (context, url) => blurHash != null
                              ? const SizedBox.shrink()
                              : Shimmer.fromColors(
                                  baseColor: isDark
                                      ? Colors.grey[800]!
                                      : Colors.grey[300]!,
                                  highlightColor: isDark
                                      ? Colors.grey[700]!
                                      : Colors.grey[100]!,
                                  child: Container(
                                    width: maxWidth,
                                    height: maxWidth * 0.75,
                                    color: Colors.grey,
                                  ),
                                ),
                          errorWidget: (context, url, error) => Container(
                            width: maxWidth,
                            height: maxWidth * 0.75,
                            color:
                                isDark ? Colors.grey[800]! : Colors.grey[300]!,
                            child: Icon(
                              Icons.broken_image,
                              size: 40,
                              color: theme.iconTheme.color,
                            ),
                          ),
                        ),
                      CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        width: maxWidth,
                        height: maxWidth * 0.75,
                        placeholder: (context, url) => const SizedBox.shrink(),
                        errorWidget: (context, url, error) => Container(
                          width: maxWidth,
                          height: maxWidth * 0.75,
                          color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                          child: Icon(
                            Icons.broken_image,
                            size: 40,
                            color: theme.iconTheme.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (progress != null && progress! < 1.0)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 2.5,
                          backgroundColor: Colors.white30,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (caption != null && caption!.isNotEmpty)
          Container(
            width: maxWidth,
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Text(
              caption!,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 14,
              ),
            ),
          ),
      ],
    );
  }

  void _openFullScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImageViewer(imageUrl: imageUrl),
      ),
    );
  }
}

class _VideoMessageContent extends StatefulWidget {
  const _VideoMessageContent({
    required this.videoUrl,
    required this.isSentByMe,
    this.caption,
    this.duration,
    required this.theme,
    this.blurHash,
    this.thumbnailUrl,
    this.progress,
  });

  final String videoUrl;
  final bool isSentByMe;
  final String? caption;
  final int? duration;
  final ThemeData theme;
  final String? blurHash;
  final String? thumbnailUrl;
  final double? progress;

  @override
  State<_VideoMessageContent> createState() => _VideoMessageContentState();
}

class _VideoMessageContentState extends State<_VideoMessageContent> {
  Uint8List? _thumbnail;
  bool _loading = true;
  int? _actualDuration;

  @override
  void initState() {
    super.initState();
    _generateThumbnail();
    _getVideoDuration();
  }

  Future<void> _generateThumbnail() async {
    try {
      if (widget.thumbnailUrl != null) return;

      final thumbnails = await ProVideoEditor.instance.getThumbnails(
        ThumbnailConfigs(
          video: EditorVideo.network(widget.videoUrl),
          outputFormat: ThumbnailFormat.jpeg,
          timestamps: const [Duration(seconds: 1)],
          outputSize: const Size(300, 300),
          boxFit: ThumbnailBoxFit.cover,
        ),
      );

      if (thumbnails.isNotEmpty) {
        _thumbnail = thumbnails.first;
      }
    } catch (e) {
      debugPrint('Error generating thumbnail: $e');
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _getVideoDuration() async {
    try {
      final controller = VideoPlayerController.network(widget.videoUrl);
      await controller.initialize();
      if (mounted) {
        setState(() {
          _actualDuration = controller.value.duration.inSeconds;
        });
      }
      controller.dispose();
    } catch (e) {
      debugPrint('Error getting video duration: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.theme.brightness == Brightness.dark;
    final maxWidth = MediaQuery.of(context).size.width * 0.7;
    final bubbleColor = widget.isSentByMe
        ? (isDark ? const Color(0xFF005D4B) : const Color(0xFFDCF8C6))
        : (isDark ? const Color(0xFF202C33) : Colors.white);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _openFullScreen(context),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: maxWidth,
                  height: maxWidth * 0.75,
                  color: isDark ? Colors.grey[800] : Colors.grey[300],
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.blurHash != null)
                        BlurHash(
                          hash: widget.blurHash!,
                          imageFit: BoxFit.cover,
                        ),
                      if (widget.thumbnailUrl != null && !_loading)
                        CachedNetworkImage(
                          imageUrl: widget.thumbnailUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => widget.blurHash != null
                              ? const SizedBox.shrink()
                              : Shimmer.fromColors(
                                  baseColor: isDark
                                      ? Colors.grey[800]!
                                      : Colors.grey[300]!,
                                  highlightColor: isDark
                                      ? Colors.grey[700]!
                                      : Colors.grey[100]!,
                                  child: Container(color: Colors.grey),
                                ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.black26,
                            child: Center(
                              child: Icon(
                                Icons.videocam,
                                color: widget.theme.iconTheme.color,
                                size: 48,
                              ),
                            ),
                          ),
                        ),
                      if (_thumbnail != null && !_loading)
                        Image.memory(_thumbnail!, fit: BoxFit.cover),
                      if (_loading ||
                          (_thumbnail == null && widget.thumbnailUrl == null))
                        Center(
                          child: _loading
                              ? CircularProgressIndicator(
                                  color: widget.theme.primaryColor,
                                )
                              : Icon(
                                  Icons.videocam,
                                  color: widget.theme.iconTheme.color,
                                  size: 48,
                                ),
                        ),
                      Container(color: Colors.black.withOpacity(0.25)),
                      const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                      if (_actualDuration != null || widget.duration != null)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _formatDuration(Duration(
                                  seconds:
                                      _actualDuration ?? widget.duration!)),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (widget.progress != null && widget.progress! < 1.0)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        value: widget.progress,
                        strokeWidth: 2.5,
                        backgroundColor: Colors.white30,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.theme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.caption != null && widget.caption!.isNotEmpty)
          Container(
            width: maxWidth,
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Text(
              widget.caption!,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openFullScreen(BuildContext context) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullScreenVideoPlayer(
          videoUrl: widget.videoUrl,
          theme: widget.theme,
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

class _VoiceMessageContent extends StatefulWidget {
  const _VoiceMessageContent({
    required this.audioUrl,
    required this.isSentByMe,
    this.senderAvatar,
    this.duration,
    required this.theme,
    this.progress,
  });

  final String audioUrl;
  final bool isSentByMe;
  final String? senderAvatar;
  final int? duration;
  final ThemeData theme;
  final double? progress;

  @override
  State<_VoiceMessageContent> createState() => _VoiceMessageContentState();
}

class _VoiceMessageContentState extends State<_VoiceMessageContent> {
  late final PlayerController playerController;
  bool isPlaying = false;
  bool isLoading = true;
  bool isSeeking = false;
  int currentPosition = 0;
  int? totalDuration;

  @override
  void initState() {
    super.initState();
    playerController = PlayerController();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      await playerController.preparePlayer(
        path: widget.audioUrl,
        shouldExtractWaveform: true,
        noOfSamples: 100,
        volume: 1.0,
      );

      final duration = await playerController.getDuration(DurationType.max);
      totalDuration = duration;

      playerController.onPlayerStateChanged.listen((state) {
        if (mounted) {
          setState(() {
            isPlaying = state == PlayerState.playing;
          });
        }
      });

      playerController.onCurrentDurationChanged.listen((duration) {
        if (mounted && !isSeeking) {
          setState(() {
            currentPosition = duration;
          });
        }
      });

      playerController.onCompletion.listen((_) {
        if (mounted) {
          setState(() {
            isPlaying = false;
            currentPosition = 0;
          });
        }
      });
    } catch (e) {
      debugPrint('Error initializing player: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    playerController.dispose();
    super.dispose();
  }

  String _formatDuration(int milliseconds) {
    final seconds = (milliseconds / 1000).round();
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.theme.brightness == Brightness.dark;
    final bubbleColor = widget.isSentByMe
        ? (isDark ? const Color(0xFF005D4B) : const Color(0xFFDCF8C6))
        : (isDark ? const Color(0xFF202C33) : Colors.white);

    final displayDuration = isPlaying
        ? currentPosition
        : (widget.duration != null
            ? widget.duration! * 1000
            : (totalDuration != null ? totalDuration! : 0));

    final durationText = _formatDuration(displayDuration);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (!widget.isSentByMe && widget.senderAvatar != null)
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(widget.senderAvatar!),
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        if (isPlaying) {
                          await playerController.pausePlayer();
                        } else {
                          playerController.setFinishMode(
                              finishMode: FinishMode.pause);
                          await playerController.startPlayer();
                        }
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 16,
                            color: widget.theme.iconTheme.color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AudioFileWaveforms(
                        size: Size(MediaQuery.of(context).size.width * 0.5, 24),
                        playerController: playerController,
                        waveformType: WaveformType.long,
                        playerWaveStyle: PlayerWaveStyle(
                          fixedWaveColor:
                              isDark ? Colors.grey[500]! : Colors.grey[400]!,
                          liveWaveColor: widget.theme.primaryColor,
                          waveCap: StrokeCap.round,
                          scaleFactor: 0.8,
                          spacing: 4,
                          showSeekLine: true,
                          seekLineThickness: 2,
                          seekLineColor: widget.theme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      durationText,
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.progress != null && widget.progress! < 1.0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        value: widget.progress,
                        strokeWidth: 2.5,
                        backgroundColor: Colors.white30,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.theme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AudioMessageContent extends StatefulWidget {
  const _AudioMessageContent({
    required this.audioUrl,
    required this.fileName,
    this.fileSize,
    this.duration,
    required this.isSentByMe,
    required this.theme,
    this.progress,
  });

  final String audioUrl;
  final String fileName;
  final String? fileSize;
  final int? duration;
  final bool isSentByMe;
  final ThemeData theme;
  final double? progress;

  @override
  State<_AudioMessageContent> createState() => _AudioMessageContentState();
}

class _AudioMessageContentState extends State<_AudioMessageContent> {
  late final PlayerController playerController;
  bool isPlaying = false;
  bool isLoading = true;
  bool isSeeking = false;
  int currentPosition = 0;
  int? totalDuration;

  @override
  void initState() {
    super.initState();
    playerController = PlayerController();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      await playerController.preparePlayer(
        path: widget.audioUrl,
        shouldExtractWaveform: true,
        noOfSamples: 100,
        volume: 1.0,
      );

      final duration = await playerController.getDuration(DurationType.max);
      totalDuration = duration;

      playerController.onPlayerStateChanged.listen((state) {
        if (mounted) {
          setState(() {
            isPlaying = state == PlayerState.playing;
          });
        }
      });

      playerController.onCurrentDurationChanged.listen((duration) {
        if (mounted && !isSeeking) {
          setState(() {
            currentPosition = duration;
          });
        }
      });

      playerController.onCompletion.listen((_) {
        if (mounted) {
          setState(() {
            isPlaying = false;
            currentPosition = 0;
          });
        }
      });
    } catch (e) {
      debugPrint('Error initializing player: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    playerController.dispose();
    super.dispose();
  }

  String _formatDuration(int milliseconds) {
    final seconds = (milliseconds / 1000).round();
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.theme.brightness == Brightness.dark;
    final bubbleColor = widget.isSentByMe
        ? (isDark ? const Color(0xFF005D4B) : const Color(0xFFDCF8C6))
        : (isDark ? const Color(0xFF202C33) : Colors.white);

    final displayDuration = isPlaying
        ? currentPosition
        : (widget.duration != null
            ? widget.duration! * 1000
            : (totalDuration != null ? totalDuration! : 0));

    final durationText = _formatDuration(displayDuration);

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () async {
                  if (isPlaying) {
                    await playerController.pausePlayer();
                  } else {
                    playerController.setFinishMode(
                        finishMode: FinishMode.pause);
                    await playerController.startPlayer();
                  }
                },
                child: Container(
                  width: 48,
                  height: 48,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isPlaying ? Icons.music_note : Icons.headphones,
                          size: 20,
                          color: widget.theme.iconTheme.color,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          durationText,
                          style: TextStyle(
                            fontSize: 10,
                            color: widget.theme.textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AudioFileWaveforms(
                      size: Size(MediaQuery.of(context).size.width * 0.5, 24),
                      playerController: playerController,
                      waveformType: WaveformType.long,
                      playerWaveStyle: PlayerWaveStyle(
                        fixedWaveColor:
                            isDark ? Colors.grey[500]! : Colors.grey[400]!,
                        liveWaveColor: widget.theme.primaryColor,
                        waveCap: StrokeCap.round,
                        scaleFactor: 0.8,
                        spacing: 4,
                        showSeekLine: true,
                        seekLineThickness: 2,
                        seekLineColor: widget.theme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: widget.theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                    if (widget.fileSize != null)
                      Text(
                        widget.fileSize!,
                        style: TextStyle(
                          fontSize: 12,
                          color: widget.theme.textTheme.bodySmall?.color,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (widget.progress != null && widget.progress! < 1.0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  value: widget.progress,
                  strokeWidth: 2.5,
                  backgroundColor: Colors.white30,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    widget.theme.primaryColor,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DocumentMessageContent extends StatelessWidget {
  const _DocumentMessageContent({
    required this.documentUrl,
    required this.fileName,
    this.fileSize,
    required this.theme,
    this.progress,
  });

  final String documentUrl;
  final String fileName;
  final String? fileSize;
  final ThemeData theme;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final fileExt = fileName.split('.').last.toLowerCase();

    IconData icon;
    Color iconColor;

    switch (fileExt) {
      case 'pdf':
        icon = Icons.picture_as_pdf;
        iconColor = Colors.red;
        break;
      case 'doc':
      case 'docx':
        icon = Icons.description;
        iconColor = Colors.blue;
        break;
      case 'xls':
      case 'xlsx':
        icon = Icons.table_chart;
        iconColor = Colors.green;
        break;
      case 'ppt':
      case 'pptx':
        icon = Icons.slideshow;
        iconColor = Colors.orange;
        break;
      case 'txt':
        icon = Icons.text_snippet;
        iconColor = Colors.grey;
        break;
      default:
        icon = Icons.insert_drive_file;
        iconColor = theme.iconTheme.color ?? Colors.grey;
    }

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 40,
                color: iconColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (fileSize != null)
                      Text(
                        '$fileSize â¢ ${fileExt.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.download,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                onPressed: () async {
                  try {
                    await OpenFilex.open(documentUrl);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to open document')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        if (progress != null && progress! < 1.0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2.5,
                  backgroundColor: Colors.white30,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.primaryColor,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FullScreenImageViewer extends StatelessWidget {
  const _FullScreenImageViewer({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.primaryDelta != null &&
              details.primaryDelta!.abs() > 20) {
            Navigator.of(context).pop();
          }
        },
        child: Stack(
          children: [
            Center(
              child: Hero(
                tag: imageUrl,
                child: PhotoView(
                  imageProvider: CachedNetworkImageProvider(imageUrl),
                  backgroundDecoration:
                      const BoxDecoration(color: Colors.black),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2.0,
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  size: 30,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FullScreenVideoPlayer extends StatefulWidget {
  const _FullScreenVideoPlayer({
    required this.videoUrl,
    required this.theme,
  });

  final String videoUrl;
  final ThemeData theme;

  @override
  State<_FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<_FullScreenVideoPlayer> {
  late VideoPlayerController _videoController;
  late ChewieController _chewieController;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoController = VideoPlayerController.network(widget.videoUrl);
    await _videoController.initialize();
    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      fullScreenByDefault: true,
      additionalOptions: (BuildContext context) => [
        OptionItem(
          onTap: (ctx) => Navigator.pop(ctx),
          iconData: Icons.close,
          title: 'Close',
        ),
      ],
    );
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _chewieController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.primaryDelta != null &&
              details.primaryDelta!.abs() > 20) {
            Navigator.of(context).pop();
          }
        },
        child: Stack(
          children: [
            Center(
              child: _loading
                  ? CircularProgressIndicator(color: widget.theme.primaryColor)
                  : Chewie(controller: _chewieController),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  size: 28,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StackedReactions extends StatelessWidget {
  const StackedReactions({
    super.key,
    required this.reactions,
    required this.size,
    required this.stackedOffset,
    required this.isRTL,
    this.onTap,
  });

  final List<String> reactions;
  final double size;
  final double stackedOffset;
  final bool isRTL;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      width: size + (reactions.length - 1) * stackedOffset,
      height: size,
      child: Stack(
        children: [
          for (int i = 0; i < reactions.length; i++)
            Positioned(
              left: isRTL ? null : i * stackedOffset,
              right: isRTL ? i * stackedOffset : null,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? Colors.grey[900]! : Colors.white,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    reactions[i],
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}