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

import '/custom_code/widgets/index.dart';
import '/custom_code/actions/index.dart';
import '/flutter_flow/custom_functions.dart';

// Custom widget imports
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:vibration/vibration.dart';
import 'package:chewie/chewie.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:pro_video_editor/pro_video_editor.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:blurhash/blurhash.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';

// Local imports
import 'edit_media.dart';
import 'chat_app_bar.dart';
import 'message_bubble.dart';
import 'message_input_bar.dart';
import 'quick_reaction_bar.dart';
import '/custom_code/actions/initialize_supabase_social.dart';

class ChatPage extends StatefulWidget {
  final double? width;
  final double? height;
  final String chatRoomId;
  final String currentUserId;
  final String chatName;
  final String? chatImage;
  final bool isGroup;
  final Color primaryColor;
  final String? lightBackgroundImage;
  final String? darkBackgroundImage;
  final List<Map<String, dynamic>> groupMembers;
  final Function(String storyId)? onStoryTapped;
  final int videoMaxMinutes;
  final int videoMaxSizeMB;
  final int groupMembersCount;
  final DateTime? lastSeen;
  final bool isOnline;
  final Widget? isSeniorPastor;
  final Widget? isVerified;
  final Future<void> Function(bool isGroup, String chatId)? onClickingAppBar;
  final Future<void> Function(String chatId)? onClickGroupInfo;
  final Future<void> Function(String chatId)? onClickGroupMedia;
  final Future<void> Function(String chatId, String userToReportId)?
      onClickReportUser;
  final Future<void> Function(String chatId, String userToExitId)?
      onClickExitGroup;

  const ChatPage({
    Key? key,
    this.width,
    this.height,
    required this.chatRoomId,
    required this.currentUserId,
    required this.chatName,
    this.chatImage,
    required this.isGroup,
    this.primaryColor = const Color(0xFF4B39EF),
    this.lightBackgroundImage,
    this.darkBackgroundImage,
    this.groupMembers = const [],
    this.onStoryTapped,
    this.videoMaxMinutes = 15,
    this.videoMaxSizeMB = 30,
    this.groupMembersCount = 0,
    this.lastSeen,
    this.isOnline = false,
    this.isSeniorPastor,
    this.isVerified,
    this.onClickingAppBar,
    this.onClickGroupInfo,
    this.onClickGroupMedia,
    this.onClickReportUser,
    this.onClickExitGroup,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  final Map<String, GlobalKey<MessageBubbleState>> _messageKeys = {};
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ImagePicker _imagePicker = ImagePicker();
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  Positioned? _reactionPosition;
  bool _isLoading = true;
  String? _currentlyPlayingAudioUrl;
  bool _isOnline = false;

  List<Map<String, dynamic>> _messages = [];
  bool _isSelectionMode = false;
  Set<String> _selectedMessageIds = {};
  Timer? _selectionModeTimer;
  Map<String, dynamic>? _replyingToMessage;

  final Map<String, Map<String, List<String>>> _messageReactions = {};
  final Map<String, double> _uploadProgress = {};
  final Map<String, double> _downloadProgress = {};

  bool _showScrollToBottom = false;
  Timer? _scrollHideTimer;
  bool _hasMoreMessages = true;
  bool _isLoadingMore = false;
  final int _messagesPerPage = 20;

  final _messageCache = <String, Widget>{};
  final _replyPreviewCache = <String, Widget>{};

  late final RealtimeChannel _chatChannel;
  late final StreamSubscription<List<Map<String, dynamic>>>
      _messagesSubscription;
  late final StreamSubscription<AuthState> _authSubscription;

  final List<String> _errorQueue = [];
  bool _showingError = false;
  String? _userToReportId;
  String? _userToExitId;

  @override
  void initState() {
    super.initState();
    _isOnline = widget.isOnline;
    _userToExitId = widget.currentUserId;

    if (!widget.isGroup && widget.groupMembers.isNotEmpty) {
      final otherUser = widget.groupMembers.firstWhere(
        (member) => member['id'] != widget.currentUserId,
        orElse: () => {},
      );
      _userToReportId = otherUser['id'];
    }

    _initializeChat();
    _setupScrollListeners();
    _setupOnlineStatusListener();

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _currentlyPlayingAudioUrl =
              state == PlayerState.playing ? _currentlyPlayingAudioUrl : null;
        });
      }
    });

    _authSubscription =
        Supabase.instance.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedOut) {
        _cleanupResources();
      } else if (event.event == AuthChangeEvent.signedIn) {
        _initializeChat();
      }
    });
  }

  void _setupOnlineStatusListener() {
    if (!widget.isGroup && widget.groupMembers.isNotEmpty) {
      final otherUser = widget.groupMembers.firstWhere(
        (member) => member['id'] != widget.currentUserId,
        orElse: () => {},
      );

      if (otherUser.isNotEmpty && otherUser['id'] != null) {
        final otherUserId = otherUser['id'] as String;

        setState(() {
          _isOnline = otherUser['is_online'] ?? false;
        });

        final subscription = supabaseSocial
            .from('profiles')
            .stream(primaryKey: ['id'])
            .eq('id', otherUserId)
            .listen((data) {
              if (data.isNotEmpty && mounted) {
                setState(() {
                  _isOnline = data.first['is_online'] as bool;
                });
              }
            });

        _subscriptions.add(subscription);
      }
    }
  }

  void _setupScrollListeners() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels <
          _scrollController.position.maxScrollExtent - 200) {
        if (!_showScrollToBottom) {
          setState(() => _showScrollToBottom = true);
        }
        _scrollHideTimer?.cancel();
        _scrollHideTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _showScrollToBottom = false);
        });
      } else {
        setState(() => _showScrollToBottom = false);
      }

      if (_scrollController.position.pixels < 200 &&
          _hasMoreMessages &&
          !_isLoadingMore) {
        _loadMoreMessages();
      }
    });
  }

  Future<void> _initializeChat() async {
    try {
      setState(() => _isLoading = true);
      await _setupRealtimeListener();
      await _loadInitialMessages();
      await _markChatAsRead();
    } catch (e) {
      _queueError('Failed to initialize chat: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _setupRealtimeListener() async {
    _chatChannel = supabaseSocial.channel('chat_${widget.chatRoomId}');

    _messagesSubscription = supabaseSocial
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_room_id', widget.chatRoomId)
        .order('created_at')
        .map((messages) => messages.where((msg) {
              return !_messages.any((m) => m['id'] == msg['id']);
            }).toList())
        .listen(_handleNewMessages, onError: (error) {
          _queueError('Realtime message error: ${error.toString()}');
        });

    _chatChannel.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'messages',
      callback: (payload) {
        final updatedMessage = payload.newRecord;
        final index =
            _messages.indexWhere((m) => m['id'] == updatedMessage['id']);
        if (index != -1) {
          setState(() {
            _messages[index] = {
              ..._messages[index],
              ...updatedMessage,
            };
            _messageCache.removeWhere(
                (key, _) => key.startsWith('${updatedMessage['id']}_'));
          });
        }
      },
    );

    _chatChannel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'message_reactions',
      callback: (payload) {
        _fetchReactionsForMessage(payload.newRecord['message_id'])
            .catchError((e) {
          _queueError('Failed to fetch reactions: ${e.toString()}');
        });
      },
    );

    await _chatChannel.subscribe();
  }

  Future<void> _loadInitialMessages() async {
    try {
      final messages = await supabaseSocial
          .from('messages')
          .select('*')
          .eq('chat_room_id', widget.chatRoomId)
          .order('created_at', ascending: false)
          .limit(_messagesPerPage)
          .timeout(const Duration(seconds: 10));

      if (messages.length < _messagesPerPage) {
        _hasMoreMessages = false;
      }

      setState(() {
        _messages = messages.reversed.toList();
      });

      await _fetchReactionsForMessages(
          _messages.map((m) => m['id'] as String).toList());

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    } catch (e) {
      _queueError('Failed to load messages: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> _loadMoreMessages() async {
    if (_isLoadingMore || !_hasMoreMessages) return;

    setState(() => _isLoadingMore = true);

    try {
      final oldestMessageDate = _messages.first['created_at'];

      final olderMessages = await supabaseSocial
          .from('messages')
          .select('*')
          .eq('chat_room_id', widget.chatRoomId)
          .lt('created_at', oldestMessageDate)
          .order('created_at', ascending: false)
          .limit(_messagesPerPage)
          .timeout(const Duration(seconds: 10));

      if (olderMessages.isEmpty) {
        setState(() => _hasMoreMessages = false);
      } else {
        await _fetchReactionsForMessages(
            olderMessages.map((m) => m['id'] as String).toList());

        setState(() {
          _messages.insertAll(0, olderMessages.reversed.toList());
          _messageCache.clear();
        });
      }
    } catch (e) {
      _queueError('Failed to load older messages: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  void _handleNewMessages(List<Map<String, dynamic>> newMessages) {
    if (newMessages.isEmpty) return;

    setState(() {
      _messages.addAll(newMessages);
      _messageCache.removeWhere((key, _) =>
          newMessages.any((msg) => key.startsWith('${msg['id']}_')));
    });

    _fetchReactionsForMessages(
            newMessages.map((m) => m['id'] as String).toList())
        .catchError((e) {
      _queueError('Failed to fetch reactions: ${e.toString()}');
    });

    final unreadMessages = newMessages
        .where((msg) => msg['sender_id'] != widget.currentUserId)
        .toList();

    if (unreadMessages.isNotEmpty) {
      _markMessagesAsRead(unreadMessages.map((m) => m['id'] as String).toList())
          .catchError((e) {
        _queueError('Failed to mark messages as read: ${e.toString()}');
      });
    }

    _scrollToBottom();
  }

  Future<void> _fetchReactionsForMessages(List<String> messageIds) async {
    try {
      final reactions = await supabaseSocial
          .from('message_reactions')
          .select('message_id, emoji, user_id')
          .inFilter('message_id', messageIds)
          .timeout(const Duration(seconds: 5));

      setState(() {
        for (final reaction in reactions) {
          final messageId = reaction['message_id'] as String;
          final emoji = reaction['emoji'] as String;
          final userId = reaction['user_id'] as String;

          _messageReactions[messageId] ??= {};
          _messageReactions[messageId]![emoji] ??= [];
          if (!_messageReactions[messageId]![emoji]!.contains(userId)) {
            _messageReactions[messageId]![emoji]!.add(userId);
          }
        }
      });
    } catch (e) {
      _queueError('Failed to fetch reactions: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> _fetchReactionsForMessage(String messageId) async {
    try {
      final reactions = await supabaseSocial
          .from('message_reactions')
          .select('emoji, user_id')
          .eq('message_id', messageId)
          .timeout(const Duration(seconds: 5));

      setState(() {
        _messageReactions[messageId] = {};
        for (final reaction in reactions) {
          final emoji = reaction['emoji'] as String;
          final userId = reaction['user_id'] as String;

          _messageReactions[messageId]![emoji] ??= [];
          if (!_messageReactions[messageId]![emoji]!.contains(userId)) {
            _messageReactions[messageId]![emoji]!.add(userId);
          }
        }
      });
    } catch (e) {
      _queueError('Failed to fetch reactions: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> _markMessagesAsRead(List<String> messageIds) async {
    try {
      await supabaseSocial
          .from('messages')
          .update({'status': 'read'})
          .inFilter('id', messageIds)
          .eq('chat_room_id', widget.chatRoomId)
          .timeout(const Duration(seconds: 5));

      await supabaseSocial
          .from('chat_participants')
          .update({'last_read_at': DateTime.now().toIso8601String()})
          .eq('user_id', widget.currentUserId)
          .eq('chat_room_id', widget.chatRoomId)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      _queueError('Failed to mark messages as read: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> _markChatAsRead() async {
    try {
      await supabaseSocial
          .from('messages')
          .update({'status': 'read'})
          .eq('chat_room_id', widget.chatRoomId)
          .eq('status', 'delivered')
          .neq('sender_id', widget.currentUserId)
          .timeout(const Duration(seconds: 5));

      await supabaseSocial
          .from('chat_participants')
          .update({'last_read_at': DateTime.now().toIso8601String()})
          .eq('user_id', widget.currentUserId)
          .eq('chat_room_id', widget.chatRoomId)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      _queueError('Failed to mark chat as read: ${e.toString()}');
    }
  }

  Future<void> _sendMessage(String messageText) async {
    if (messageText.trim().isEmpty) return;

    try {
      Map<String, dynamic>? repliedToMessage;
      if (_replyingToMessage != null) {
        repliedToMessage = await supabaseSocial
            .from('messages')
            .select('*')
            .eq('id', _replyingToMessage!['id'])
            .single()
            .timeout(const Duration(seconds: 5));
      }

      final newMessage = {
        'chat_room_id': widget.chatRoomId,
        'sender_id': widget.currentUserId,
        'content': messageText,
        'type': 'text',
        'status': 'sent',
        'reply_to': _replyingToMessage?['id'],
        'reply_to_message_type': repliedToMessage?['type'],
        'reply_to_message_content': repliedToMessage?['content'],
        'reply_to_sender_name': repliedToMessage?['sender_name'],
      };

      await supabaseSocial
          .from('messages')
          .insert(newMessage)
          .timeout(const Duration(seconds: 5));

      setState(() {
        _replyingToMessage = null;
        _messageController.clear();
      });

      Navigator.of(context, rootNavigator: true).pop();
      _scrollToBottom();
    } catch (e) {
      if (e is TimeoutException) {
        _queueError('Network timeout. Please check your connection.');
      } else {
        _queueError('Failed to send message: ${e.toString()}');
      }
      rethrow;
    }
  }

  Future<void> _sendFileMessage({
    required String filePath,
    required String type,
    String? caption,
    int? duration,
    String? fileName,
    String? fileSize,
    String? blurHash,
    String? thumbnailUrl,
  }) async {
    if (!mounted) return;

    final file = File(filePath);
    final fileExtension = p.extension(filePath).replaceFirst('.', '');
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = '${type}s/$timestamp.$fileExtension';
    final uploadKey = storagePath;

    try {
      setState(() => _uploadProgress[uploadKey] = 0.0);

      final random = Random();
      int simulatedProgress = 0;

      while (simulatedProgress < 70 && mounted) {
        final increment = 5 + random.nextInt(15);
        simulatedProgress = (simulatedProgress + increment).clamp(0, 70);

        setState(() => _uploadProgress[uploadKey] = simulatedProgress / 100);
        await Future.delayed(Duration(milliseconds: 50 + random.nextInt(250)));
      }

      final uploadTask =
          supabaseSocial.storage.from('chat').upload(storagePath, file);
      await uploadTask.timeout(const Duration(minutes: 2));

      for (int i = 7; i <= 10; i++) {
        if (!mounted) return;
        setState(() => _uploadProgress[uploadKey] = i / 10);
        await Future.delayed(const Duration(milliseconds: 100));
      }

      final fileUrl =
          supabaseSocial.storage.from('chat').getPublicUrl(storagePath);

      final newMessage = {
        'chat_room_id': widget.chatRoomId,
        'sender_id': widget.currentUserId,
        'content': fileUrl,
        'type': type,
        'status': 'sent',
        'caption': caption,
        'duration': duration,
        'file_name': fileName ?? p.basename(filePath),
        'file_size': fileSize ?? _formatFileSize(await file.length()),
        'reply_to': _replyingToMessage?['id'],
        'reply_to_message_type': _replyingToMessage?['type'],
        'reply_to_message_content': _replyingToMessage?['content'],
        'reply_to_sender_name': _replyingToMessage?['sender_name'],
        'blur_hash': blurHash,
        'thumbnail_url': thumbnailUrl,
      };

      if (type == 'image' || type == 'video') {
        final dimensions = await _getMediaDimensions(file, type);
        newMessage.addAll(dimensions);
      }

      await supabaseSocial.from('messages').insert(newMessage);

      if (mounted) {
        setState(() {
          _uploadProgress.remove(uploadKey);
          _replyingToMessage = null;
        });
      }

      Navigator.of(context, rootNavigator: true).pop();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        setState(() => _uploadProgress[uploadKey] = -1.0);
        await Future.delayed(const Duration(seconds: 1));
        setState(() => _uploadProgress.remove(uploadKey));
      }

      _queueError(
          'Failed to send ${type == 'voice' ? 'voice message' : type}: ${e.toString()}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _getMediaDimensions(
      File file, String type) async {
    if (type == 'image') {
      final bytes = await file.readAsBytes();
      final image = await decodeImageFromList(bytes);
      return {
        'width': image.width,
        'height': image.height,
      };
    } else if (type == 'video') {
      final controller = VideoPlayerController.file(file);
      try {
        await controller.initialize();
        final size = controller.value.size;
        await controller.dispose();
        return {
          'width': size.width.toInt(),
          'height': size.height.toInt(),
        };
      } catch (_) {
        await controller.dispose();
        return {'width': 0, 'height': 0};
      }
    }
    return {};
  }

  Future<void> _sendVoiceMessage(String path, int duration) async {
    await _sendFileMessage(
      filePath: path,
      type: 'voice',
      duration: duration,
    );
  }

  Future<void> _sendImage(String path, [String? caption]) async {
    final file = File(path);
    final bytes = await file.readAsBytes();
    final decodedImage = await decodeImageFromList(bytes);

    final thumbnailBytes = await _generateImageThumbnail(path);
    String? thumbnailUrl;
    String? blurHash;

    if (thumbnailBytes != null) {
      blurHash = await BlurHash.encode(thumbnailBytes, 4, 3);

      final thumbnailPath =
          'chat/thumbnails/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await supabaseSocial.storage
          .from('chat')
          .uploadBinary(thumbnailPath, thumbnailBytes)
          .timeout(const Duration(seconds: 15));

      thumbnailUrl =
          supabaseSocial.storage.from('chat').getPublicUrl(thumbnailPath);
    }

    await _sendFileMessage(
      filePath: path,
      type: 'image',
      caption: caption,
      blurHash: blurHash,
      thumbnailUrl: thumbnailUrl,
    );
  }

  Future<void> _sendVideo(String path, [String? caption]) async {
    final file = File(path);
    final controller = VideoPlayerController.file(file);
    try {
      await controller.initialize().timeout(const Duration(seconds: 10));
      final duration = controller.value.duration.inSeconds;

      final thumbnailList = await ProVideoEditor.instance.getThumbnails(
        ThumbnailConfigs(
          video: EditorVideo.file(File(path)),
          outputFormat: ThumbnailFormat.jpeg,
          timestamps: const [Duration(seconds: 1)],
          outputSize: const Size(200, 200),
          boxFit: ThumbnailBoxFit.cover,
        ),
      );

      final thumbnailBytes =
          thumbnailList.isNotEmpty ? thumbnailList.first : null;

      String? blurHash;
      String? thumbnailUrl;

      if (thumbnailBytes != null) {
        blurHash = await BlurHash.encode(thumbnailBytes, 4, 3);

        final thumbnailPath =
            'chat/thumbnails/${DateTime.now().millisecondsSinceEpoch}.jpg';
        await supabaseSocial.storage
            .from('chat')
            .uploadBinary(thumbnailPath, thumbnailBytes)
            .timeout(const Duration(seconds: 15));

        thumbnailUrl =
            supabaseSocial.storage.from('chat').getPublicUrl(thumbnailPath);
      }

      await controller.dispose();

      await _sendFileMessage(
        filePath: path,
        type: 'video',
        caption: caption,
        duration: duration,
        blurHash: blurHash,
        thumbnailUrl: thumbnailUrl,
      );
    } catch (e) {
      await controller.dispose();
      _queueError('Failed to process video: ${e.toString()}');
      rethrow;
    }
  }

  Future<Uint8List?> _generateImageThumbnail(String imagePath) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();

      final result = await FlutterImageCompress.compressWithList(
        bytes,
        minHeight: 200,
        minWidth: 200,
        quality: 70,
      );

      return result;
    } catch (e) {
      debugPrint('Error generating image thumbnail: $e');
      return null;
    }
  }

  Future<void> _sendAudio(String path) async {
    await _sendFileMessage(
      filePath: path,
      type: 'audio',
      fileName: p.basename(path),
      fileSize: _formatFileSize(File(path).lengthSync()),
    );
  }

  Future<void> _sendDocument(String path) async {
    await _sendFileMessage(
      filePath: path,
      type: 'document',
      fileName: p.basename(path),
      fileSize: _formatFileSize(File(path).lengthSync()),
    );
  }

  Future<void> _addReaction(String messageId, String emoji) async {
    try {
      final existingReaction = await supabaseSocial
          .from('message_reactions')
          .select()
          .eq('message_id', messageId)
          .eq('user_id', widget.currentUserId)
          .maybeSingle()
          .timeout(const Duration(seconds: 5));

      if (existingReaction != null) {
        if (existingReaction['emoji'] == emoji) {
          await supabaseSocial
              .from('message_reactions')
              .delete()
              .eq('id', existingReaction['id'])
              .timeout(const Duration(seconds: 5));
        } else {
          await supabaseSocial
              .from('message_reactions')
              .update({'emoji': emoji})
              .eq('id', existingReaction['id'])
              .timeout(const Duration(seconds: 5));
        }
      } else {
        await supabaseSocial.from('message_reactions').insert({
          'message_id': messageId,
          'user_id': widget.currentUserId,
          'emoji': emoji,
        }).timeout(const Duration(seconds: 5));
      }

      Vibration.vibrate(duration: 30);
    } catch (e) {
      _queueError('Failed to add reaction: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> _handleMessageLongPress(String messageId) async {
    setState(() {
      _reactionPosition = null;

      if (_selectedMessageIds.contains(messageId)) {
        _selectedMessageIds.remove(messageId);
        if (_selectedMessageIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedMessageIds.add(messageId);
        _isSelectionMode = true;
      }

      if (_selectedMessageIds.length == 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showReactionDialogue(messageId);
        });
      }
    });

    _selectionModeTimer?.cancel();
    _selectionModeTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isSelectionMode = false;
          _selectedMessageIds.clear();
          _reactionPosition = null;
        });
      }
    });
    _messageCache.removeWhere((key, _) => key.startsWith('${messageId}_'));
  }

  Future<void> _showReactionDialogue(String messageId) async {
    final renderBox = _messageKeys[messageId]
        ?.currentContext
        ?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final position = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLeftAligned = !_isMessageFromCurrentUser(messageId);

    await Future.delayed(const Duration(milliseconds: 50));

    setState(() {
      _reactionPosition = Positioned(
        top: position.dy - 60,
        left: isLeftAligned ? position.dx : null,
        right: isLeftAligned ? null : screenWidth - position.dx - size.width,
        child: QuickReactionBar(
          key: ValueKey(messageId),
          messageId: messageId,
          onReactionSelected: (emoji) async {
            await _addReaction(messageId, emoji);
            setState(() => _reactionPosition = null);
          },
          onMorePressed: () async {
            setState(() => _reactionPosition = null);
            await _openFullEmojiPicker(messageId);
          },
        ),
      );
    });
  }

  Future<void> _showAttachmentSheet() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Send Media',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                children: [
                  _buildAttachmentOption(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    onTap: _pickGalleryMedia,
                  ),
                  _buildAttachmentOption(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    onTap: _pickCameraImage,
                  ),
                  _buildAttachmentOption(
                    icon: Icons.audiotrack,
                    label: 'Audio',
                    onTap: _pickAudio,
                  ),
                  _buildAttachmentOption(
                    icon: Icons.insert_drive_file,
                    label: 'Document',
                    onTap: _pickDocument,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Future<dynamic> Function() onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: widget.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 28, color: widget.primaryColor),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Future<dynamic> _pickGalleryMedia() async {
    try {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.95,
          child: EditMedia(
            maxVideos: 3,
            maxImages: 10,
            maxVideoMinutes: widget.videoMaxMinutes,
            maxVideoSizeMB: widget.videoMaxSizeMB,
            buttonsColor: widget.primaryColor,
            buttonFontsColor: Colors.white,
            onSend: (mediaFiles, caption, blurhashes, thumbnails) async {
              if (mediaFiles.isNotEmpty) {
                for (int i = 0; i < mediaFiles.length; i++) {
                  final media = mediaFiles[i];
                  final tempDir = await getTemporaryDirectory();
                  final tempFile = File('${tempDir.path}/${media.name}');
                  await tempFile.writeAsBytes(media.bytes!);

                  if (media.name?.endsWith('.mp4') == true ||
                      media.name?.endsWith('.mov') == true) {
                    await _sendVideo(tempFile.path, caption);
                  } else {
                    await _sendImage(tempFile.path, caption);
                  }
                  await tempFile.delete();
                }
              }
              Navigator.of(context).pop();
            },
          ),
        ),
      );
    } catch (e) {
      _queueError('Failed to pick media: ${e.toString()}');
    }
  }

  Future<void> _pickCameraImage() async {
    try {
      final XFile? image =
          await _imagePicker.pickImage(source: ImageSource.camera);
      if (image != null) {
        final tempDir = await getTemporaryDirectory();
        final tempFile = File(
            '${tempDir.path}/camera_image_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await tempFile.writeAsBytes(await image.readAsBytes());

        await _showImageEditorFromFile(tempFile.path);
        await tempFile.delete();
      }
    } catch (e) {
      _queueError('Failed to capture image: ${e.toString()}');
    }
  }

  Future<void> _showImageEditorFromFile(String path) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final originalFile = File(path);

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.95,
          child: EditMedia(
            maxVideos: 0,
            maxImages: 1,
            maxVideoMinutes: widget.videoMaxMinutes,
            maxVideoSizeMB: widget.videoMaxSizeMB,
            buttonsColor: widget.primaryColor,
            buttonFontsColor: Colors.white,
            onSend: (mediaFiles, caption, blurhashes, thumbnails) async {
              if (mediaFiles.isNotEmpty) {
                final editedTempFile = File(
                    '${tempDir.path}/edited_image_${DateTime.now().millisecondsSinceEpoch}.jpg');
                await editedTempFile.writeAsBytes(mediaFiles.first.bytes!);
                await _sendImage(editedTempFile.path, caption);
                await editedTempFile.delete();
              }
              if (path.startsWith(tempDir.path)) {
                await originalFile.delete();
              }
              Navigator.of(context).pop();
            },
          ),
        ),
      );
    } catch (e) {
      _queueError('Failed to edit image: ${e.toString()}');
    }
  }

  Future<dynamic> _pickAudio() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a', 'aac'],
      );
      if (result != null && result.files.single.path != null) {
        await _sendAudio(result.files.single.path!);
      }
    } catch (e) {
      _queueError('Failed to pick audio: ${e.toString()}');
    }
  }

  Future<dynamic> _pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'xls',
          'xlsx',
          'ppt',
          'pptx',
          'txt'
        ],
      );
      if (result != null && result.files.single.path != null) {
        await _sendDocument(result.files.single.path!);
      }
    } catch (e) {
      _queueError('Failed to pick document: ${e.toString()}');
    }
  }

  Future<dynamic> _openFullEmojiPicker(String messageId) async {
    try {
      await showModalBottomSheet(
        context: context,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (context) {
          return SizedBox(
            height: 320,
            child: EmojiPicker(
              onEmojiSelected: (category, emoji) async {
                Navigator.pop(context);
                await _addReaction(messageId, emoji.emoji);
              },
              config: Config(
                emojiViewConfig: EmojiViewConfig(
                  emojiSizeMax: 28,
                  columns: 8,
                  backgroundColor: Theme.of(context).cardColor,
                ),
                categoryViewConfig: CategoryViewConfig(
                  backgroundColor: Theme.of(context).cardColor,
                  iconColor: Theme.of(context).iconTheme.color!,
                  iconColorSelected: Theme.of(context).primaryColor,
                  indicatorColor: Theme.of(context).primaryColor,
                ),
              ),
            ),
          );
        },
      );
    } catch (e) {
      _queueError('Failed to open emoji picker: ${e.toString()}');
    }
  }

  bool _isMessageFromCurrentUser(String messageId) {
    final message = _messages.firstWhere((m) => m['id'] == messageId);
    return message['sender_id'] == widget.currentUserId;
  }

  Future<void> _handleReplyToMessage(String messageId) async {
    try {
      final message = _messages.firstWhere((m) => m['id'] == messageId);
      setState(() => _replyingToMessage = message);
      _scrollToBottom();
    } catch (e) {
      _queueError('Failed to reply to message: ${e.toString()}');
    }
  }

  Future<void> _cancelReply() async {
    setState(() => _replyingToMessage = null);
  }

  Future<void> _handleMediaTap(Map<String, dynamic> message) async {
    try {
      if ((message['type'] == 'audio' || message['type'] == 'voice') &&
          _currentlyPlayingAudioUrl != null &&
          _currentlyPlayingAudioUrl != message['content']) {
        await _audioPlayer.stop();
      }

      switch (message['type']) {
        case 'image':
          await _showFullScreenImage(message['content']);
          break;
        case 'video':
          await _playVideo(message['content']);
          break;
        case 'audio':
        case 'voice':
          await _playAudio(message['content']);
          break;
        case 'document':
          await _openDocument(message['content'], message['file_name']);
          break;
        case 'storyReply':
          if (widget.onStoryTapped != null && message['story_id'] != null) {
            await widget.onStoryTapped!(message['story_id']);
          }
          break;
      }
    } catch (e) {
      _queueError('Failed to handle media: ${e.toString()}');
    }
  }

  Future<void> _playAudio(String url) async {
    try {
      if (_currentlyPlayingAudioUrl == url) {
        await _audioPlayer.pause();
        setState(() => _currentlyPlayingAudioUrl = null);
        return;
      }

      await _audioPlayer.play(UrlSource(url));
      setState(() => _currentlyPlayingAudioUrl = url);
    } catch (e) {
      _queueError('Failed to play audio: ${e.toString()}');
    }
  }

  Future<void> _playVideo(String url) async {
    try {
      _videoPlayerController?.dispose();
      _chewieController?.dispose();

      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(url));
      await _videoPlayerController!
          .initialize()
          .timeout(const Duration(seconds: 10));

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        fullScreenByDefault: true,
      );

      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          content: Stack(
            children: [
              Chewie(controller: _chewieController!),
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    Navigator.pop(context);
                    _chewieController?.pause();
                  },
                ),
              ),
            ],
          ),
        ),
      );

      _chewieController?.dispose();
      _videoPlayerController?.dispose();
    } catch (e) {
      _queueError('Failed to play video: ${e.toString()}');
      _chewieController?.dispose();
      _videoPlayerController?.dispose();
    }
  }

  Future<void> _openDocument(String url, String fileName) async {
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      _queueError('Failed to open document: ${e.toString()}');
    }
  }

  Future<void> _showFullScreenImage(String imageUrl) async {
    try {
      await showDialog(
        context: context,
        builder: (context) => Dialog.fullscreen(
          child: Stack(
            children: [
              InteractiveViewer(
                child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      _queueError('Failed to show image: ${e.toString()}');
    }
  }

  Future<void> _showReactionUsers(String messageId) async {
    try {
      final emojiMap = _messageReactions[messageId] ?? {};

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) => Container(
          padding: const EdgeInsets.all(16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.emoji_emotions),
                title: Text(
                  'Reactions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: emojiMap.entries.map((entry) {
                    final emoji = entry.key;
                    final users = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child:
                              Text(emoji, style: const TextStyle(fontSize: 18)),
                        ),
                        ...users.map((userId) {
                          final isCurrentUser = userId == widget.currentUserId;
                          final message =
                              _messages.firstWhere((m) => m['id'] == messageId);
                          final senderId = message['sender_id'];
                          final isSender = userId == senderId;

                          final avatarUrl = userId == widget.currentUserId
                              ? widget.chatImage ?? ''
                              : userId == senderId
                                  ? message['sender_avatar']
                                  : widget.isGroup
                                      ? widget.groupMembers.firstWhere(
                                              (m) => m['id'] == userId,
                                              orElse: () => {})['avatar'] ??
                                          ''
                                      : widget.chatImage ?? '';

                          final displayName = userId == widget.currentUserId
                              ? 'You'
                              : userId == senderId
                                  ? message['sender_name']
                                  : widget.isGroup
                                      ? widget.groupMembers.firstWhere(
                                              (m) => m['id'] == userId,
                                              orElse: () =>
                                                  {'name': 'User'})['name'] ??
                                          'User'
                                      : widget.chatName;

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: NetworkImage(avatarUrl ?? ''),
                            ),
                            title: Row(
                              children: [
                                Expanded(child: Text(displayName ?? 'Unknown')),
                                Text('reacted with $emoji'),
                              ],
                            ),
                            subtitle: isSender ? const Text('Author') : null,
                            trailing: isCurrentUser
                                ? IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () async {
                                      await _removeReaction(messageId, emoji);
                                      Navigator.pop(context);
                                    },
                                  )
                                : null,
                          );
                        }).toList(),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      _queueError('Failed to show reactions: ${e.toString()}');
    }
  }

  Future<void> _removeReaction(String messageId, String emoji) async {
    try {
      await supabaseSocial
          .from('message_reactions')
          .delete()
          .eq('message_id', messageId)
          .eq('user_id', widget.currentUserId)
          .eq('emoji', emoji)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      _queueError('Failed to remove reaction: ${e.toString()}');
      rethrow;
    }
  }

  Widget _buildMessageBubble(Map<String, dynamic> message, int index) {
    final isCurrentUser = message['sender_id'] == widget.currentUserId;
    final showAvatar = widget.isGroup &&
        !isCurrentUser &&
        (index == _messages.length - 1 ||
            _messages[index + 1]['sender_id'] != message['sender_id']);

    final messageKey = GlobalKey<MessageBubbleState>();
    _messageKeys[message['id']] = messageKey;

    final cacheKey =
        '${message['id']}_${_isSelectionMode}_${_selectedMessageIds.contains(message['id'])}';
    if (_messageCache.containsKey(cacheKey)) {
      return _messageCache[cacheKey]!;
    }

    final bubble = MessageBubble(
      key: messageKey,
      messageId: message['id'],
      isHighlighted: _selectedMessageIds.contains(message['id']),
      message: message['content'] ?? '',
      timestamp: _formatTime(message['created_at']),
      isSentByMe: isCurrentUser,
      senderName: message['sender_name'] ?? 'Unknown',
      senderAvatar: message['sender_avatar'] ?? '',
      showSenderName: widget.isGroup && !isCurrentUser,
      messageType: message['type'],
      status: message['status'],
      caption: message['caption'],
      replyToMessageType: message['type'] == 'storyReply'
          ? null
          : message['reply_to_message_type'],
      replyToMessageContent: message['type'] == 'storyReply'
          ? null
          : message['reply_to_message_content'],
      replyToSenderName: message['type'] == 'storyReply'
          ? null
          : message['reply_to_sender_name'],
      storyType: message['type'] == 'storyReply'
          ? message['reply_to_message_type']
          : null,
      storyContent: message['type'] == 'storyReply'
          ? message['reply_to_message_content']
          : null,
      storyCaption:
          message['type'] == 'storyReply' ? message['story_caption'] : null,
      storyBackgroundColorHex: message['type'] == 'storyReply'
          ? message['story_background_color']
          : null,
      blurHash: message['blur_hash'],
      thumbnailUrl: message['thumbnail_url'],
      progress:
          _uploadProgress[message['id']] ?? _downloadProgress[message['id']],
      width: message['width']?.toDouble(),
      height: message['height']?.toDouble(),
      onTap: () async {
        if (_isSelectionMode) {
          await _handleMessageLongPress(message['id']);
        } else {
          await _handleMediaTap(message);
        }
      },
      onLongPress: () async {
        await _handleMessageLongPress(message['id']);
      },
      onReply: () async {
        await _handleReplyToMessage(message['id']);
      },
      onReact: (emoji) async {
        await _addReaction(message['id'], emoji);
      },
      onReactionTap: () async {
        await _showReactionUsers(message['id']);
      },
      showAvatar: showAvatar,
      primaryColor: widget.primaryColor,
      isSelected: _selectedMessageIds.contains(message['id']),
      storyId: message['type'] == 'storyReply'
          ? message['story_id'] ?? message['id']
          : message['id'],
      onStoryTap: widget.onStoryTapped != null
          ? (storyId) async {
              await widget.onStoryTapped!(storyId);
            }
          : null,
    );

    _messageCache[cacheKey] = bubble;
    return bubble;
  }

  Widget _buildReplyPreview(Map<String, dynamic> message) {
    final cacheKey = 'reply_${message['id']}';
    if (_replyPreviewCache.containsKey(cacheKey)) {
      return _replyPreviewCache[cacheKey]!;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stripColor = message['sender_id'] == widget.currentUserId
        ? Colors.white.withOpacity(0.8)
        : widget.primaryColor;

    final preview = Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[700] : Colors.grey[200],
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
                  message['sender_name'] ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                _getReplyPreviewText(message, isDark),
              ],
            ),
          ),
          if (message['type'] == 'image' || message['type'] == 'video')
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                image: message['type'] == 'image'
                    ? DecorationImage(
                        image: NetworkImage(message['content'] ?? ''),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: message['type'] == 'video'
                  ? const Icon(Icons.play_arrow, size: 20)
                  : null,
            ),
        ],
      ),
    );

    _replyPreviewCache[cacheKey] = preview;
    return preview;
  }

  Widget _getReplyPreviewText(Map<String, dynamic> message, bool isDark) {
    switch (message['type']) {
      case 'text':
        return Text(
          message['content'] ?? '',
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
            Icon(Icons.image,
                size: 16, color: isDark ? Colors.white70 : Colors.grey),
            const SizedBox(width: 4),
            Text('Photo',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black54,
                )),
          ],
        );
      case 'video':
        return Row(
          children: [
            Icon(Icons.videocam,
                size: 16, color: isDark ? Colors.white70 : Colors.grey),
            const SizedBox(width: 4),
            Text('Video',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black54,
                )),
            if (message['duration'] != null) ...[
              const SizedBox(width: 4),
              Text(
                _formatDuration(Duration(seconds: message['duration'])),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ],
        );
      case 'audio':
      case 'voice':
        return Row(
          children: [
            Icon(Icons.mic,
                size: 16, color: isDark ? Colors.white70 : Colors.grey),
            const SizedBox(width: 4),
            Text(
              message['type'] == 'voice' ? 'Voice Message' : 'Audio',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            if (message['duration'] != null) ...[
              const SizedBox(width: 4),
              Text(
                _formatDuration(Duration(seconds: message['duration'])),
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
            Icon(Icons.insert_drive_file,
                size: 16, color: isDark ? Colors.white70 : Colors.grey),
            const SizedBox(width: 4),
            Text('Document',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black54,
                )),
          ],
        );
      case 'storyReply':
        return Row(
          children: [
            Icon(Icons.collections_bookmark,
                size: 16, color: isDark ? Colors.white70 : Colors.grey),
            const SizedBox(width: 4),
            Text('Story Reply',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black54,
                )),
          ],
        );
      default:
        return Text(
          message['content'] ?? '',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
    }
  }

  String _formatTime(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      return DateFormat('HH:mm').format(dateTime);
    } catch (e) {
      return '--:--';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    final i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes);
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  Future<void> _exitSelectionMode() async {
    setState(() {
      _isSelectionMode = false;
      _selectedMessageIds.clear();
    });
    _selectionModeTimer?.cancel();
  }

  Widget _buildLoadingIndicator() {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[800]!
          : Colors.grey[300]!,
      highlightColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[700]!
          : Colors.grey[100]!,
      child: Column(
        children: List.generate(
            10,
            (index) => Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 8.0, horizontal: 16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              height: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.6,
                              height: 12,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.4,
                              height: 12,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
      ),
    );
  }

  void _queueError(String message) {
    _errorQueue.add(message);
    if (!_showingError) {
      _showNextError();
    }
  }

  void _showNextError() {
    if (_errorQueue.isEmpty) {
      _showingError = false;
      return;
    }

    _showingError = true;
    final error = _errorQueue.removeAt(0);

    ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            content: Text(error),
            duration: const Duration(seconds: 3),
          ),
        )
        .closed
        .then((_) {
      if (mounted) {
        _showNextError();
      }
    });
  }

  void _cleanupResources() {
    _messagesSubscription.cancel();
    _chatChannel.unsubscribe();
    _authSubscription.cancel();
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _audioPlayer.dispose();
    _scrollController.dispose();
    _messageController.dispose();
    _scrollHideTimer?.cancel();
    _selectionModeTimer?.cancel();

    // Cancel all subscriptions
    for (final sub in _subscriptions) {
      sub.cancel();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && mounted) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _deleteSelectedMessages() async {
    final messageIds = _selectedMessageIds.toList();
    try {
      await supabaseSocial
          .from('messages')
          .delete()
          .inFilter('id', messageIds)
          .timeout(const Duration(seconds: 5));

      setState(() {
        _messages.removeWhere((m) => _selectedMessageIds.contains(m['id']));
        _selectedMessageIds.clear();
        _isSelectionMode = false;
        _messageCache.clear();
      });
    } catch (e) {
      _queueError('Failed to delete messages: ${e.toString()}');
    }
  }

  Future<void> _copySelectedMessage() async {
    final message = _messages.firstWhere(
      (m) => _selectedMessageIds.contains(m['id']),
    );
    await Clipboard.setData(ClipboardData(text: message['content'] ?? ''));
    _queueError('Message copied');
    _exitSelectionMode();
  }

  Future<void> _replyToSelectedMessage() async {
    final message = _messages.firstWhere(
      (m) => _selectedMessageIds.contains(m['id']),
    );
    setState(() {
      _replyingToMessage = message;
      _isSelectionMode = false;
      _selectedMessageIds.clear();
    });
    _scrollToBottom();
  }

  Future<void> _handleVoiceMessage(String path) async {
    final audioPlayer = AudioPlayer();
    await audioPlayer.setSourceDeviceFile(path);
    final duration = await audioPlayer.getDuration();
    await _sendVoiceMessage(path, duration?.inSeconds ?? 0);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final defaultChatImage = widget.isGroup
        ? 'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/d2ycyq8qaxkk/ERRORiMAGE(12).png'
        : 'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/sample1-uiub4b/assets/flowobhc8je1/profileAvatar.png';

    return Theme(
      data: FlexColorScheme.light(
        colors: FlexSchemeColor.from(primary: widget.primaryColor),
        surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
        blendLevel: 20,
        subThemesData: const FlexSubThemesData(
          blendOnLevel: 20,
          blendOnColors: false,
        ),
        useMaterial3: true,
      ).toTheme,
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: ChatAppBar(
              chatName: widget.chatName,
              chatImage: widget.chatImage ?? defaultChatImage,
              isOnline: _isOnline,
              isGroup: widget.isGroup,
              isSelectionMode: _isSelectionMode,
              selectedCount: _selectedMessageIds.length,
              onBackPressed: _isSelectionMode ? _exitSelectionMode : null,
              onDeletePressed:
                  _isSelectionMode ? _deleteSelectedMessages : null,
              onCopyPressed: _isSelectionMode ? _copySelectedMessage : null,
              onReplyPressed: _isSelectionMode ? _replyToSelectedMessage : null,
              onClickReportUser: widget.onClickReportUser,
              onClickingAppBar: widget.onClickingAppBar,
              onClickGroupInfo: widget.onClickGroupInfo,
              onClickGroupMedia: widget.onClickGroupMedia,
              onClickExitGroup: widget.onClickExitGroup,
              groupMembersCount: widget.groupMembersCount,
              lastSeen: widget.lastSeen,
              chatId: widget.chatRoomId,
              userToReportId: _userToReportId,
              userToExitId: _userToExitId,
              isSeniorPastor: widget.isSeniorPastor,
              isVerified: widget.isVerified,
            ),
            body: GestureDetector(
              onTap: _exitSelectionMode,
              child: Stack(
                children: [
                  if (widget.lightBackgroundImage != null ||
                      widget.darkBackgroundImage != null)
                    Positioned.fill(
                      child: Image.network(
                        Theme.of(context).brightness == Brightness.dark
                            ? widget.darkBackgroundImage ??
                                widget.lightBackgroundImage!
                            : widget.lightBackgroundImage ??
                                widget.darkBackgroundImage!,
                        fit: BoxFit.cover,
                        opacity: const AlwaysStoppedAnimation(0.1),
                      ),
                    ),
                  Column(
                    children: [
                      Expanded(
                        child: _isLoading
                            ? _buildLoadingIndicator()
                            : CustomScrollView(
                                controller: _scrollController,
                                reverse: false,
                                slivers: [
                                  if (_isLoadingMore)
                                    const SliverToBoxAdapter(
                                      child: Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                    ),
                                  SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        return _buildMessageBubble(
                                          _messages[index],
                                          index,
                                        );
                                      },
                                      childCount: _messages.length,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      MessageInputBar(
                        hintText: 'Type a message...',
                        emojiPickerBackgroundColor:
                            Theme.of(context).colorScheme.surface,
                        emojiPickerIconColor:
                            Theme.of(context).colorScheme.onSurface,
                        sendButtonColor: widget.primaryColor,
                        onSendMessage: _sendMessage,
                        onRecordAudio: _handleVoiceMessage,
                        onAttachFile: _showAttachmentSheet,
                        onTakePhoto: _pickCameraImage,
                        replyPreview: _replyingToMessage != null
                            ? _buildReplyPreview(_replyingToMessage!)
                            : null,
                        onCancelReply: _cancelReply,
                      ),
                    ],
                  ),
                  if (_reactionPosition != null) _reactionPosition!,
                  if (_showScrollToBottom)
                    Positioned(
                      bottom: 100,
                      right: 16,
                      child: FloatingActionButton(
                        mini: true,
                        backgroundColor: widget.primaryColor,
                        foregroundColor: Colors.white,
                        onPressed: _scrollToBottom,
                        child: const Icon(Icons.arrow_downward),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _cleanupResources();
    super.dispose();
  }
}