import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entity/user_entity.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../injection/locator.dart';

class ChatMessage {
  final String id;
  final String text;
  final DateTime timestamp;
  final bool isMe;
  final bool isSystem;
  final bool isGift;
  final String? giftEmoji;
  final int? giftCoins;
  final String? giftCaption;
  final bool isImage;
  final String? imageUrl;
  final bool isVoice;
  final int? voiceDuration; // in seconds
  final String? voiceUrl;
  final bool isVideo;
  final String? videoUrl;

  ChatMessage({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isMe,
    this.isSystem = false,
    this.isGift = false,
    this.giftEmoji,
    this.giftCoins,
    this.giftCaption,
    this.isImage = false,
    this.imageUrl,
    this.isVoice = false,
    this.voiceDuration,
    this.voiceUrl,
    this.isVideo = false,
    this.videoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'isMe': isMe,
      'isSystem': isSystem,
      'isGift': isGift,
      'giftEmoji': giftEmoji,
      'giftCoins': giftCoins,
      'giftCaption': giftCaption,
      'isImage': isImage,
      'imageUrl': imageUrl,
      'isVoice': isVoice,
      'voiceDuration': voiceDuration,
      'voiceUrl': voiceUrl,
      'isVideo': isVideo,
      'videoUrl': videoUrl,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isMe: json['isMe'] as bool,
      isSystem: json['isSystem'] as bool? ?? false,
      isGift: json['isGift'] as bool? ?? false,
      giftEmoji: json['giftEmoji'] as String?,
      giftCoins: json['giftCoins'] as int?,
      giftCaption: json['giftCaption'] as String?,
      isImage: json['isImage'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      isVoice: json['isVoice'] as bool? ?? false,
      voiceDuration: json['voiceDuration'] as int?,
      voiceUrl: json['voiceUrl'] as String?,
      isVideo: json['isVideo'] as bool? ?? false,
      videoUrl: json['videoUrl'] as String?,
    );
  }
}

class ChatState {
  final List<UserEntity> activeChats;
  final Map<String, List<ChatMessage>> chatHistory;
  final Map<String, bool> typingStatus;
  final Map<String, int> unreadCounts;

  ChatState({
    required this.activeChats,
    required this.chatHistory,
    required this.typingStatus,
    required this.unreadCounts,
  });

  factory ChatState.initial() {
    return ChatState(
      activeChats: const [],
      chatHistory: const {},
      typingStatus: const {},
      unreadCounts: const {},
    );
  }

  ChatState copyWith({
    List<UserEntity>? activeChats,
    Map<String, List<ChatMessage>>? chatHistory,
    Map<String, bool>? typingStatus,
    Map<String, int>? unreadCounts,
  }) {
    return ChatState(
      activeChats: activeChats ?? this.activeChats,
      chatHistory: chatHistory ?? this.chatHistory,
      typingStatus: typingStatus ?? this.typingStatus,
      unreadCounts: unreadCounts ?? this.unreadCounts,
    );
  }
}

class ChatCubit extends Cubit<ChatState> {
  final LocalStorageService _storage = locator<LocalStorageService>();
  Timer? _typingTimer;

  ChatCubit() : super(ChatState.initial());

  void initializeChats(List<UserEntity> users) {
    if (users.isEmpty) return;

    final active = users.take(5).toList();
    final Map<String, List<ChatMessage>> history = {};
    final Map<String, int> unreads = {};
    final Map<String, bool> typing = {};

    for (int i = 0; i < active.length; i++) {
      final user = active[i];
      final localMsgs = _storage.getChatHistory(user.id);
      if (localMsgs.isNotEmpty) {
        history[user.id] = localMsgs
            .map((m) => ChatMessage.fromJson(m))
            .toList();
      } else {
        List<ChatMessage> defaultMsgs = [];
        if (i == 0) {
          defaultMsgs = [
            ChatMessage(
              id: 'sys_1',
              text:
                  'Meet at the venue - your exact location stays private. Have a great date!',
              timestamp: DateTime.now().subtract(const Duration(hours: 2)),
              isMe: false,
              isSystem: true,
            ),
            ChatMessage(
              id: 'msg_1',
              text:
                  'I really love the vibe of your cloud forest photos! Let\'s go there.',
              timestamp: DateTime.now().subtract(const Duration(minutes: 90)),
              isMe: false,
            ),
            ChatMessage(
              id: 'msg_2',
              text: 'If you\'re as fun in person as your profile, I\'m in.',
              timestamp: DateTime.now().subtract(const Duration(minutes: 60)),
              isMe: true,
            ),
            ChatMessage(
              id: 'gift_1',
              text: 'Rose sent',
              timestamp: DateTime.now().subtract(const Duration(minutes: 50)),
              isMe: true,
              isGift: true,
              giftEmoji: '🌹',
              giftCoins: 10,
              giftCaption: '"A little something to brighten your day 🌹"',
            ),
          ];
          typing[user.id] = true;
        } else if (i == 1) {
          defaultMsgs = [
            ChatMessage(
              id: 'msg_3',
              text: 'Hey! Are you free this weekend for coffee?',
              timestamp: DateTime.now().subtract(const Duration(hours: 5)),
              isMe: false,
            ),
          ];
          unreads[user.id] = 1;
        } else if (i == 2) {
          defaultMsgs = [
            ChatMessage(
              id: 'msg_4',
              text: 'That roadside chai story is so relatable. Let\'s go!',
              timestamp: DateTime.now().subtract(const Duration(days: 1)),
              isMe: false,
            ),
            ChatMessage(
              id: 'msg_5',
              text: 'Hahaha yes, it was a crazy trek!',
              timestamp: DateTime.now().subtract(const Duration(hours: 20)),
              isMe: true,
            ),
          ];
        }

        history[user.id] = defaultMsgs;
        for (final m in defaultMsgs) {
          _storage.saveChatMessage(user.id, m.toJson());
        }
      }
    }

    emit(
      ChatState(
        activeChats: active,
        chatHistory: history,
        typingStatus: typing,
        unreadCounts: unreads,
      ),
    );
  }

  void markAsRead(String userId) {
    if (state.unreadCounts.containsKey(userId)) {
      final updatedUnreads = Map<String, int>.from(state.unreadCounts)
        ..remove(userId);
      emit(state.copyWith(unreadCounts: updatedUnreads));
    }
  }

  void _addAndPersistMessage(String userId, ChatMessage message) {
    final currentHistory = List<ChatMessage>.from(
      state.chatHistory[userId] ?? [],
    );
    currentHistory.add(message);

    final updatedHistory = Map<String, List<ChatMessage>>.from(
      state.chatHistory,
    );
    updatedHistory[userId] = currentHistory;

    emit(state.copyWith(chatHistory: updatedHistory));
    _storage.saveChatMessage(userId, message.toJson());
  }

  void sendMessage(String userId, String text) {
    if (text.trim().isEmpty) return;

    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      timestamp: DateTime.now(),
      isMe: true,
    );

    _addAndPersistMessage(userId, newMessage);
    _simulatePartnerReply(userId);
  }

  void sendImageMessage(String userId, String path) {
    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: 'Sent an image',
      timestamp: DateTime.now(),
      isMe: true,
      isImage: true,
      imageUrl: path,
    );

    _addAndPersistMessage(userId, newMessage);
    _simulatePartnerReply(userId);
  }

  void sendVideoMessage(String userId, String path) {
    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: 'Sent a video introduction',
      timestamp: DateTime.now(),
      isMe: true,
      isVideo: true,
      videoUrl: path,
    );

    _addAndPersistMessage(userId, newMessage);
    _simulatePartnerReply(userId);
  }

  void sendVoiceMessage(String userId, String path, int durationSeconds) {
    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: 'Voice message',
      timestamp: DateTime.now(),
      isMe: true,
      isVoice: true,
      voiceDuration: durationSeconds,
      voiceUrl: path,
    );

    _addAndPersistMessage(userId, newMessage);
    _simulatePartnerReply(userId);
  }

  void sendRoseGift(String userId) {
    final newGift = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: 'Rose sent',
      timestamp: DateTime.now(),
      isMe: true,
      isGift: true,
      giftEmoji: '🌹',
      giftCoins: 10,
      giftCaption: '"A little something to brighten your day 🌹"',
    );

    _addAndPersistMessage(userId, newGift);
  }

  void _simulatePartnerReply(String userId) {
    _typingTimer?.cancel();

    final typingCopy = Map<String, bool>.from(state.typingStatus);
    typingCopy[userId] = true;
    emit(state.copyWith(typingStatus: typingCopy));

    _typingTimer = Timer(const Duration(seconds: 4), () {
      final typingCopy = Map<String, bool>.from(state.typingStatus);
      typingCopy.remove(userId);

      final reply = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: 'That sounds perfect! Let\'s do it! 😊',
        timestamp: DateTime.now(),
        isMe: false,
      );

      emit(state.copyWith(typingStatus: typingCopy));
      _addAndPersistMessage(userId, reply);
    });
  }

  @override
  Future<void> close() {
    _typingTimer?.cancel();
    return super.close();
  }
}
