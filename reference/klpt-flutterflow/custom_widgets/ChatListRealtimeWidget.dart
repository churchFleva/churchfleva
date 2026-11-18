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

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import '/custom_code/actions/initialize_supabase_social.dart';
import 'dart:async';
import 'package:photo_view/photo_view.dart';

class ChatListRealtimeWidget extends StatefulWidget {
  const ChatListRealtimeWidget({
    super.key,
    this.width,
    this.height,
    this.onTap,
    required this.authUser,
    this.scrollToIndex,
    this.isOtherSeniorPastor,
    this.isOtherVerified,
    this.primaryColor = const Color(0xFF128C7E),
    this.secondaryColor = const Color(0xFF075E54),
    this.tertiaryColor = const Color(0xFF25D366),
    this.chatNameColor = Colors.black,
    this.lastMessageIconColor = Colors.grey,
    this.lastMessageColor = Colors.grey,
    this.unreadMessageCountColor = Colors.white,
    this.bottomSheetBgColor = Colors.white,
    this.bottomSheetIconsColor = Colors.black,
    this.bottomSheetFontColor = Colors.black,
    this.searchQuery,
    this.activeFilter,
    this.dividerColor = const Color(0xFFE0E0E0),
  });

  final double? width;
  final double? height;
  final Future Function(String chatId)? onTap;
  final String authUser;
  final int? scrollToIndex;
  final Widget? isOtherSeniorPastor;
  final Widget? isOtherVerified;
  final Color primaryColor;
  final Color secondaryColor;
  final Color tertiaryColor;
  final Color chatNameColor;
  final Color lastMessageIconColor;
  final Color lastMessageColor;
  final Color unreadMessageCountColor;
  final Color bottomSheetBgColor;
  final Color bottomSheetIconsColor;
  final Color bottomSheetFontColor;
  final String? searchQuery;
  final ChatFilter? activeFilter;
  final Color dividerColor;

  @override
  State<ChatListRealtimeWidget> createState() => _ChatListRealtimeWidgetState();
}

class _ChatListRealtimeWidgetState extends State<ChatListRealtimeWidget> {
  List<ChatListItemStruct> _chats = [];
  List<ChatListItemStruct> _filteredChats = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  late RealtimeChannel _realtimeChannel;
  Timer? _debounceTimer;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _initializeAndFetchData();
  }

  @override
  void didUpdateWidget(ChatListRealtimeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_deepEquals(oldWidget.searchQuery, widget.searchQuery) ||
        oldWidget.activeFilter != widget.activeFilter) {
      _debounceTimer?.cancel();
      _debounceTimer =
          Timer(const Duration(milliseconds: 300), _safeApplyFilters);
    }
  }

  bool _deepEquals(String? a, String? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    return a == b;
  }

  Future<void> _initializeAndFetchData() async {
    try {
      if (!isSupabaseSocialInitialized) {
        await initializeSupabaseSocial();
      }

      await _fetchChatList();
      if (!_isDisposed) {
        _setupRealtimeSubscription();
      }
    } catch (e, stack) {
      _handleError('Initialization error', e, stack);
    }
  }

  Future<void> _fetchChatList({int retryCount = 0}) async {
    if (_isDisposed) return;

    try {
      _safeSetState(() {
        _isLoading = true;
        _hasError = false;
      });

      final response = await supabaseSocial
          .rpc('get_user_chats', params: {'user_uuid': widget.authUser})
          .select()
          .timeout(const Duration(seconds: 15));

      final chats = (response as List).map((chat) {
        return ChatListItemStruct(
          chatId: chat['chat_room_id']?.toString() ?? '',
          chatName: chat['name']?.toString() ?? 'Unknown Chat',
          avatarUrl: chat['avatar_url']?.toString() ?? '',
          isGroup: chat['is_group'] as bool? ?? false,
          lastMessageContent: chat['last_message_content']?.toString() ?? '',
          lastMessageTimestamp: chat['last_message_time'] != null
              ? _parseDateTime(chat['last_message_time'])
              : null,
          lastMessageSenderId: chat['last_message_sender_id']?.toString() ?? '',
          lastMessageSenderName:
              chat['last_message_sender_name']?.toString() ?? '',
          lastMessageType: chat['last_message_type']?.toString() ?? 'text',
          lastMessageStatus: chat['last_message_status']?.toString() ?? '',
          unreadCount: (chat['unread_count'] as num?)?.toInt() ?? 0,
          otherUserId: chat['other_user_id']?.toString() ?? '',
          otherUserName: chat['other_user_name']?.toString() ?? '',
          otherUserAvatar: chat['other_user_avatar']?.toString() ?? '',
          otherUserVerified: chat['other_user_verified'] as bool? ?? false,
          otherUserIsPastor: chat['other_user_is_pastor'] as bool? ?? false,
          otherUserIsSeniorPastor:
              chat['other_user_is_senior_pastor'] as bool? ?? false,
          otherUserIsOnline: chat['other_user_is_online'] as bool? ?? false,
          themeColor: chat['theme_color']?.toString() ?? '#128C7E',
          isMuted: chat['muted'] as bool? ?? false,
          isPinned: chat['pinned'] as bool? ?? false,
          memberCount: (chat['member_count'] as num?)?.toInt() ?? 1,
          lastMessageSenderVerified:
              chat['last_message_sender_verified'] as bool? ?? false,
          lastMessageSenderIsSeniorPastor:
              chat['last_message_sender_is_senior_pastor'] as bool? ?? false,
        );
      }).toList();

      _sortChats(chats);

      _safeSetState(() {
        _chats = chats;
        _filteredChats = List.from(chats);
        _isLoading = false;
      });

      await Future.delayed(const Duration(milliseconds: 50));
      _safeApplyFilters();
    } catch (e, stack) {
      if (retryCount < 2) {
        await Future.delayed(const Duration(seconds: 1));
        return _fetchChatList(retryCount: retryCount + 1);
      }
      _handleError('Fetch error', e, stack);
    }
  }

  DateTime? _parseDateTime(dynamic dateTime) {
    try {
      if (dateTime is DateTime) return dateTime;
      if (dateTime is String) return DateTime.parse(dateTime);
      return null;
    } catch (e) {
      debugPrint('Failed to parse date: $dateTime');
      return null;
    }
  }

  void _sortChats(List<ChatListItemStruct> chats) {
    chats.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      final aTime = a.lastMessageTimestamp ?? DateTime(1970);
      final bTime = b.lastMessageTimestamp ?? DateTime(1970);
      return bTime.compareTo(aTime);
    });
  }

  void _safeApplyFilters() {
    if (_isDisposed || !mounted) return;

    try {
      if (_chats.isEmpty) {
        _safeSetState(() => _filteredChats = []);
        return;
      }

      List<ChatListItemStruct> filtered = List.from(_chats);

      final searchTerm = widget.searchQuery?.trim().toLowerCase() ?? '';
      if (searchTerm.isNotEmpty) {
        filtered = filtered.where((chat) {
          try {
            final name = chat.isGroup
                ? chat.chatName?.toLowerCase() ?? ''
                : chat.otherUserName?.toLowerCase() ?? '';
            return name.contains(searchTerm);
          } catch (e) {
            debugPrint('Error filtering chat: $e');
            return false;
          }
        }).toList();
      }

      final effectiveFilter = widget.activeFilter ?? ChatFilter.all;
      filtered = filtered.where((chat) {
        switch (effectiveFilter) {
          case ChatFilter.groups:
            return chat.isGroup;
          case ChatFilter.individuals:
            return !chat.isGroup;
          case ChatFilter.unread:
            return chat.unreadCount > 0;
          case ChatFilter.all:
          default:
            return true;
        }
      }).toList();

      _safeSetState(() => _filteredChats = filtered);
    } catch (e, stack) {
      debugPrint('Filter error: $e\n$stack');
      _safeSetState(() => _filteredChats = List.from(_chats));
    }
  }

  void _setupRealtimeSubscription() {
    if (_isDisposed) return;

    try {
      _realtimeChannel =
          supabaseSocial.channel('chat_changes_${widget.authUser}');

      _realtimeChannel
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'chat_rooms',
            callback: (payload) => _handleRealtimeUpdate(payload),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'messages',
            callback: (payload) => _handleRealtimeUpdate(payload),
          )
          .subscribe();
    } catch (e, stack) {
      debugPrint('Realtime subscription error: $e\n$stack');
    }
  }

  void _handleRealtimeUpdate(dynamic payload) {
    if (_isDisposed) return;

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), _fetchChatList);
  }

  void _handleError(String context, dynamic error, StackTrace stack) {
    debugPrint('$context: $error\n$stack');
    if (_isDisposed) return;

    _safeSetState(() {
      _hasError = true;
      _errorMessage = _getErrorMessage(error);
      _isLoading = false;
    });
  }

  String _getErrorMessage(dynamic error) {
    if (error is TimeoutException) {
      return 'Connection timed out. Please check your network.';
    } else if (error is PostgrestException) {
      return 'Failed to load chats. Please try again.';
    }
    return 'An unexpected error occurred. Please restart the app.';
  }

  void _safeSetState(VoidCallback fn) {
    if (mounted && !_isDisposed) {
      setState(fn);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _debounceTimer?.cancel();
    try {
      _realtimeChannel.unsubscribe();
    } catch (e) {
      debugPrint('Error disposing realtime channel: $e');
    }
    super.dispose();
  }

  Future<void> _toggleMuteChat(ChatListItemStruct chat) async {
    try {
      await supabaseSocial
          .from('chat_rooms')
          .update({'muted': !chat.isMuted}).eq('id', chat.chatId);

      _safeSetState(() {
        _chats = _chats.map((c) {
          if (c.chatId == chat.chatId) {
            return c..isMuted = !c.isMuted;
          }
          return c;
        }).toList();
        _safeApplyFilters();
      });

      _showSnackBar(
        chat.isMuted ? 'Chat unmuted' : 'Chat muted',
        widget.unreadMessageCountColor,
      );
    } catch (e, stack) {
      debugPrint('Mute toggle error: $e\n$stack');
      _showSnackBar('Failed to update mute status', Colors.red);
    }
  }

  Future<void> _togglePinChat(ChatListItemStruct chat) async {
    try {
      await supabaseSocial
          .from('chat_rooms')
          .update({'pinned': !chat.isPinned}).eq('id', chat.chatId);

      _safeSetState(() {
        _chats = _chats.map((c) {
          if (c.chatId == chat.chatId) {
            return c..isPinned = !c.isPinned;
          }
          return c;
        }).toList();
        _sortChats(_chats);
        _safeApplyFilters();
      });

      _showSnackBar(
        chat.isPinned ? 'Chat unpinned' : 'Chat pinned',
        widget.unreadMessageCountColor,
      );
    } catch (e, stack) {
      debugPrint('Pin toggle error: $e\n$stack');
      _showSnackBar('Failed to update pin status', Colors.red);
    }
  }

  Future<void> _deleteChat(ChatListItemStruct chat) async {
    try {
      if (chat.isGroup) {
        final isAdmin = await supabaseSocial
            .from('chat_participants')
            .select('is_admin')
            .eq('chat_room_id', chat.chatId)
            .eq('user_id', widget.authUser)
            .maybeSingle()
            .then((data) => data?['is_admin'] as bool? ?? false);

        if (isAdmin) {
          await supabaseSocial
              .from('chat_rooms')
              .delete()
              .eq('id', chat.chatId);
        } else {
          await supabaseSocial
              .from('chat_participants')
              .delete()
              .eq('chat_room_id', chat.chatId)
              .eq('user_id', widget.authUser);
        }
      } else {
        await supabaseSocial
            .from('chat_participants')
            .delete()
            .eq('chat_room_id', chat.chatId)
            .eq('user_id', widget.authUser);
      }

      _safeSetState(() {
        _chats.removeWhere((c) => c.chatId == chat.chatId);
        _safeApplyFilters();
      });

      _showSnackBar('Chat deleted', widget.unreadMessageCountColor);
    } catch (e, stack) {
      debugPrint('Delete error: $e\n$stack');
      _showSnackBar('Failed to delete chat', Colors.red);
    }
  }

  void _showSnackBar(String message, Color textColor) {
    if (!mounted || _isDisposed) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: textColor)),
        backgroundColor: widget.primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showChatOptions(BuildContext context, ChatListItemStruct chat) {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.bottomSheetBgColor,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  chat.isMuted ? Icons.volume_up : Icons.volume_off,
                  color: widget.bottomSheetIconsColor,
                ),
                title: Text(
                  chat.isMuted ? 'Unmute chat' : 'Mute chat',
                  style: TextStyle(color: widget.bottomSheetFontColor),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _toggleMuteChat(chat);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.push_pin,
                  color: widget.bottomSheetIconsColor,
                ),
                title: Text(
                  chat.isPinned ? 'Unpin chat' : 'Pin chat',
                  style: TextStyle(color: widget.bottomSheetFontColor),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _togglePinChat(chat);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete chat',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteChat(context, chat);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteChat(BuildContext context, ChatListItemStruct chat) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete chat?'),
        content: Text(
            'Are you sure you want to delete this chat with ${chat.isGroup ? chat.chatName : chat.otherUserName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteChat(chat);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, {bool showAction = true}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          if (showAction)
            Text(
              'Start a new conversation by tapping the chat icon',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(widget.primaryColor),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_errorMessage, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: _fetchChatList,
            child: Text(
              'Retry',
              style: TextStyle(color: widget.unreadMessageCountColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _getStatusIcon(String status) {
    switch (status) {
      case 'read':
        return Icon(Icons.done_all, size: 16, color: widget.secondaryColor);
      case 'delivered':
        return Icon(Icons.done_all, size: 16, color: widget.lastMessageColor);
      case 'sent':
        return Icon(Icons.done, size: 16, color: widget.lastMessageColor);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildChatItem(ChatListItemStruct chat) {
    final displayName = chat.isGroup ? chat.chatName : chat.otherUserName;
    final avatar = chat.avatarUrl ?? '';
    final isVerified = chat.otherUserVerified;
    final isSeniorPastor = chat.otherUserIsSeniorPastor;
    final isOnline = chat.isGroup ? false : chat.otherUserIsOnline ?? false;

    String preview = chat.lastMessageContent ?? '';
    switch (chat.lastMessageType) {
      case 'image':
        preview = 'ð· Photo';
        break;
      case 'voice':
      case 'audio':
        preview = 'ð¤ Voice message';
        break;
      case 'video':
        preview = 'ð¥ Video';
        break;
      case 'document':
        preview = 'ð Document';
        break;
      case 'location':
        preview = 'ð Location';
        break;
      case 'sticker':
        preview = 'ð Sticker';
        break;
      case 'poll':
        preview = 'ð Poll';
        break;
    }

    String time = '';
    if (chat.lastMessageTimestamp != null) {
      final now = DateTime.now();
      final diff = now.difference(chat.lastMessageTimestamp!);
      if (diff.inDays == 0) {
        time = DateFormat('h:mm a').format(chat.lastMessageTimestamp!);
      } else if (diff.inDays == 1) {
        time = 'Yesterday';
      } else if (diff.inDays < 7) {
        time = DateFormat('EEEE').format(chat.lastMessageTimestamp!);
      } else {
        time = DateFormat('MMM d').format(chat.lastMessageTimestamp!);
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: chat.isPinned ? Colors.grey[100] : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: widget.dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: GestureDetector(
          onTap: () => _showAvatarInDialog(context, avatar, chat.isGroup),
          child: Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.grey[200],
                backgroundImage:
                    avatar.isNotEmpty ? NetworkImage(avatar) : null,
                child: avatar.isEmpty
                    ? Icon(chat.isGroup ? Icons.group : Icons.person,
                        color: Colors.grey[600])
                    : null,
              ),
              if (chat.isMuted)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: widget.bottomSheetBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.volume_off,
                        size: 16, color: widget.bottomSheetIconsColor),
                  ),
                ),
              if (!chat.isGroup && isOnline)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: widget.tertiaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.bottomSheetBgColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        title: Row(
          children: [
            if (chat.isPinned)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(Icons.push_pin,
                    size: 16, color: widget.secondaryColor),
              ),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      displayName ?? 'Unknown',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: widget.chatNameColor,
                      ),
                    ),
                  ),
                  if (isSeniorPastor)
                    widget.isOtherSeniorPastor ??
                        Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: Icon(Icons.star,
                              size: 16, color: widget.secondaryColor),
                        ),
                  if (isVerified)
                    widget.isOtherVerified ??
                        Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: Icon(Icons.verified,
                              size: 16, color: widget.secondaryColor),
                        ),
                ],
              ),
            ),
            if (time.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.lastMessageColor,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              // Status indicator comes first
              if (chat.lastMessageSenderId == widget.authUser &&
                  chat.lastMessageStatus != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: _getStatusIcon(chat.lastMessageStatus!),
                ),
              if (chat.lastMessageSenderId.isNotEmpty && chat.isGroup)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    '${chat.lastMessageSenderId == widget.authUser ? 'You' : chat.lastMessageSenderName}:',
                    style: TextStyle(color: widget.tertiaryColor, fontSize: 14),
                  ),
                ),
              Expanded(
                child: Text(
                  preview,
                  overflow: TextOverflow.ellipsis,
                  style:
                      TextStyle(color: widget.lastMessageColor, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
        trailing: chat.unreadCount > 0
            ? Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: widget.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    chat.unreadCount > 9 ? '9+' : '${chat.unreadCount}',
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.unreadMessageCountColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            : null,
        onTap: () async {
          if (widget.onTap != null) {
            await widget.onTap!(chat.chatId);
          }
        },
        onLongPress: () => _showChatOptions(context, chat),
      ),
    );
  }

  void _showAvatarInDialog(
      BuildContext context, String imageUrl, bool isGroup) {
    if (imageUrl.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            PhotoView(
              imageProvider: NetworkImage(imageUrl),
              backgroundDecoration:
                  const BoxDecoration(color: Colors.transparent),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
              heroAttributes: PhotoViewHeroAttributes(tag: imageUrl),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmptyStateMessage() {
    if (widget.searchQuery?.isNotEmpty ?? false) {
      return 'No chats match your search';
    }

    switch (widget.activeFilter ?? ChatFilter.all) {
      case ChatFilter.groups:
        return 'No group chats';
      case ChatFilter.individuals:
        return 'No individual chats';
      case ChatFilter.unread:
        return 'No unread messages';
      case ChatFilter.all:
      default:
        return 'No chats yet';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingIndicator();
    }

    if (_hasError) {
      return _buildErrorState();
    }

    if (_chats.isEmpty) {
      return _buildEmptyState('No chats yet');
    }

    if (_filteredChats.isEmpty) {
      return _buildEmptyState(
        _getEmptyStateMessage(),
        showAction: (widget.searchQuery?.isEmpty ?? true) &&
            (widget.activeFilter == null ||
                widget.activeFilter == ChatFilter.all),
      );
    }

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      child: ListView.builder(
        itemCount: _filteredChats.length,
        itemBuilder: (context, index) => _buildChatItem(_filteredChats[index]),
      ),
    );
  }
}