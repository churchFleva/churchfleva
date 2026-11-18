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

import 'package:intl/intl.dart';

class ChatAppBar extends StatefulWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    this.width,
    this.height,
    required this.chatName,
    this.chatImage,
    required this.isOnline,
    required this.isGroup,
    this.onBackPressed,
    this.isSelectionMode,
    required this.selectedCount,
    this.onDeletePressed,
    this.onCopyPressed,
    this.onReplyPressed,
    this.onClickReportUser,
    this.onClickingAppBar,
    this.onClickGroupInfo,
    this.onClickGroupMedia,
    this.onClickExitGroup,
    this.isSeniorPastor,
    this.isVerified,
    this.groupMembersCount = 0,
    this.lastSeen,
    required this.chatId,
    this.userToReportId,
    this.userToExitId,
  });

  final double? width;
  final double? height;
  final String chatName;
  final String? chatImage;
  final bool isOnline;
  final bool isGroup;
  final Future<void> Function()? onBackPressed;
  final bool? isSelectionMode;
  final int selectedCount;
  final Future<void> Function()? onDeletePressed;
  final Future<void> Function()? onCopyPressed;
  final Future<void> Function()? onReplyPressed;
  final Future<void> Function(String chatId, String userToReportId)?
      onClickReportUser;
  final Future<void> Function(bool isGroup, String chatId)? onClickingAppBar;
  final Future<void> Function(String chatId)? onClickGroupInfo;
  final Future<void> Function(String chatId)? onClickGroupMedia;
  final Future<void> Function(String chatId, String userToExitId)?
      onClickExitGroup;
  final Widget? isSeniorPastor;
  final Widget? isVerified;
  final int groupMembersCount;
  final DateTime? lastSeen;
  final String chatId;
  final String? userToReportId;
  final String? userToExitId;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<ChatAppBar> createState() => _ChatAppBarState();
}

class _ChatAppBarState extends State<ChatAppBar> {
  String _formatLastSeen() {
    if (widget.lastSeen == null) return 'Last seen unknown';

    final now = DateTime.now();
    final difference = now.difference(widget.lastSeen!);

    if (difference.inSeconds < 60) {
      return 'Online';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return 'Last seen $mins ${mins == 1 ? 'min' : 'mins'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'Last seen $hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return 'Last seen $days ${days == 1 ? 'day' : 'days'} ago';
    } else {
      return 'Last seen ${DateFormat('MMM d').format(widget.lastSeen!)}';
    }
  }

  String _getStatusText() {
    if (widget.isGroup) {
      return '${widget.groupMembersCount} members';
    } else {
      return widget.isOnline ? 'Online' : _formatLastSeen();
    }
  }

  Future<void> _showSelectionMenu(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.report),
              title: const Text('Report User'),
              onTap: () async {
                Navigator.pop(context);
                if (widget.onClickReportUser != null &&
                    widget.userToReportId != null) {
                  await widget.onClickReportUser!(
                      widget.chatId, widget.userToReportId!);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Reply'),
              onTap: () async {
                Navigator.pop(context);
                if (widget.onReplyPressed != null) {
                  await widget.onReplyPressed!();
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_copy),
              title: const Text('Copy'),
              onTap: () async {
                Navigator.pop(context);
                if (widget.onCopyPressed != null) {
                  await widget.onCopyPressed!();
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete'),
              onTap: () async {
                Navigator.pop(context);
                if (widget.onDeletePressed != null) {
                  await widget.onDeletePressed!();
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSelectionMode = widget.isSelectionMode ?? false;

    return AppBar(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () async {
          if (widget.onBackPressed != null) {
            await widget.onBackPressed!();
          } else {
            if (mounted) Navigator.of(context).pop();
          }
        },
      ),
      title: isSelectionMode
          ? Text(
              '${widget.selectedCount} selected',
              style: const TextStyle(fontSize: 16),
            )
          : InkWell(
              onTap: widget.onClickingAppBar != null
                  ? () async {
                      await widget.onClickingAppBar!(
                          widget.isGroup, widget.chatId);
                    }
                  : null,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    clipBehavior: Clip.antiAlias,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    child: widget.chatImage != null
                        ? Image.network(
                            widget.chatImage!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.person, size: 20),
                          )
                        : const Icon(Icons.person, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!widget.isGroup && widget.isVerified != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 4.0),
                              child: widget.isVerified!,
                            ),
                          if (!widget.isGroup && widget.isSeniorPastor != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 4.0),
                              child: widget.isSeniorPastor!,
                            ),
                          Text(
                            widget.chatName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getStatusText(),
                        style: TextStyle(
                          fontSize: 12,
                          color: widget.isOnline
                              ? Colors.green
                              : (isDark ? Colors.white70 : Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      actions: isSelectionMode
          ? [
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () => _showSelectionMenu(context),
              ),
              IconButton(
                icon: const Icon(Icons.reply),
                tooltip: 'Reply',
                onPressed: () async {
                  if (widget.onReplyPressed != null) {
                    await widget.onReplyPressed!();
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.content_copy),
                tooltip: 'Copy',
                onPressed: () async {
                  if (widget.onCopyPressed != null) {
                    await widget.onCopyPressed!();
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                tooltip: 'Delete',
                onPressed: () async {
                  if (widget.onDeletePressed != null) {
                    await widget.onDeletePressed!();
                  }
                },
              ),
            ]
          : [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) async {
                  switch (value) {
                    case 'info':
                      if (widget.isGroup && widget.onClickGroupInfo != null) {
                        await widget.onClickGroupInfo!(widget.chatId);
                      }
                      break;
                    case 'media':
                      if (widget.isGroup && widget.onClickGroupMedia != null) {
                        await widget.onClickGroupMedia!(widget.chatId);
                      }
                      break;
                    case 'report':
                      if (!widget.isGroup &&
                          widget.onClickReportUser != null &&
                          widget.userToReportId != null) {
                        await widget.onClickReportUser!(
                            widget.chatId, widget.userToReportId!);
                      }
                      break;
                    case 'exit':
                      if (widget.isGroup &&
                          widget.onClickExitGroup != null &&
                          widget.userToExitId != null) {
                        await widget.onClickExitGroup!(
                            widget.chatId, widget.userToExitId!);
                      }
                      break;
                  }
                },
                itemBuilder: (BuildContext context) => [
                  if (widget.isGroup && widget.onClickGroupInfo != null)
                    const PopupMenuItem<String>(
                      value: 'info',
                      child: Text('Group info'),
                    ),
                  if (widget.isGroup && widget.onClickGroupMedia != null)
                    const PopupMenuItem<String>(
                      value: 'media',
                      child: Text('Group media'),
                    ),
                  if (widget.isGroup && widget.onClickExitGroup != null)
                    const PopupMenuItem<String>(
                      value: 'exit',
                      child: Text('Exit group'),
                    ),
                  if (!widget.isGroup &&
                      widget.onClickReportUser != null &&
                      widget.userToReportId != null)
                    const PopupMenuItem<String>(
                      value: 'report',
                      child: Text('Report user'),
                    ),
                ],
              ),
            ],
    );
  }
}