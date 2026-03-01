import 'dart:async';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Temporarily disabled
import 'track_model.dart';

enum MessageType { text, music, image, system }

class MessageModel {
  final String messageId;
  final String chatId;
  final String senderId;
  final String receiverId;
  final MessageType messageType;
  final String content;
  final TrackModel? trackData;
  final DateTime timestamp;
  final bool isRead;
  final bool isDeleted;
  final String? replyToMessageId;
  final MessageReaction? reaction;

  MessageModel({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.messageType,
    required this.content,
    this.trackData,
    required this.timestamp,
    this.isRead = false,
    this.isDeleted = false,
    this.replyToMessageId,
    this.reaction,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      messageId: map['messageId'] ?? '',
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      messageType: MessageType.values.firstWhere(
        (type) => type.name == map['messageType'],
        orElse: () => MessageType.text,
      ),
      content: map['content'] ?? '',
      trackData: map['trackData'] != null 
          ? TrackModel.fromMap(map['trackData'])
          : null,
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp']) ?? DateTime.now()
          : DateTime.now(),
      isRead: map['isRead'] ?? false,
      isDeleted: map['isDeleted'] ?? false,
      replyToMessageId: map['replyToMessageId'],
      reaction: map['reaction'] != null 
          ? MessageReaction.fromMap(map['reaction'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'messageType': messageType.name,
      'content': content,
      'trackData': trackData?.toMap(),
      'timestamp': timestamp,
      'isRead': isRead,
      'isDeleted': isDeleted,
      'replyToMessageId': replyToMessageId,
      'reaction': reaction?.toMap(),
    };
  }

  MessageModel copyWith({
    String? messageId,
    String? chatId,
    String? senderId,
    String? receiverId,
    MessageType? messageType,
    String? content,
    TrackModel? trackData,
    DateTime? timestamp,
    bool? isRead,
    bool? isDeleted,
    String? replyToMessageId,
    MessageReaction? reaction,
  }) {
    return MessageModel(
      messageId: messageId ?? this.messageId,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      messageType: messageType ?? this.messageType,
      content: content ?? this.content,
      trackData: trackData ?? this.trackData,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      isDeleted: isDeleted ?? this.isDeleted,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      reaction: reaction ?? this.reaction,
    );
  }

  bool get isTextMessage => messageType == MessageType.text;
  bool get isMusicMessage => messageType == MessageType.music;
  bool get isImageMessage => messageType == MessageType.image;
  bool get isSystemMessage => messageType == MessageType.system;
}

class MessageReaction {
  final String emoji;
  final String userId;
  final DateTime timestamp;

  MessageReaction({
    required this.emoji,
    required this.userId,
    required this.timestamp,
  });

  factory MessageReaction.fromMap(Map<String, dynamic> map) {
    return MessageReaction(
      emoji: map['emoji'] ?? '',
      userId: map['userId'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'emoji': emoji,
      'userId': userId,
      'timestamp': timestamp,
    };
  }
}

class ChatModel {
  final String chatId;
  final List<String> participants;
  final String? lastMessageId;
  final DateTime lastMessageTime;
  final DateTime createdAt;
  final Map<String, DateTime> lastSeen;
  final bool isGroupChat;
  final String? groupName;
  final String? groupImage;

  ChatModel({
    required this.chatId,
    required this.participants,
    this.lastMessageId,
    required this.lastMessageTime,
    required this.createdAt,
    this.lastSeen = const {},
    this.isGroupChat = false,
    this.groupName,
    this.groupImage,
  });

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      chatId: map['chatId'] ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      lastMessageId: map['lastMessageId'],
      lastMessageTime: map['lastMessageTime'] != null 
          ? DateTime.tryParse(map['lastMessageTime']) ?? DateTime.now()
          : DateTime.now(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      lastSeen: Map<String, dynamic>.from(map['lastSeen'] ?? {})
          .map((key, value) => MapEntry(key, DateTime.tryParse(value) ?? DateTime.now())),
      isGroupChat: map['isGroupChat'] ?? false,
      groupName: map['groupName'],
      groupImage: map['groupImage'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'participants': participants,
      'lastMessageId': lastMessageId,
      'lastMessageTime': lastMessageTime,
      'createdAt': createdAt,
      'lastSeen': lastSeen,
      'isGroupChat': isGroupChat,
      'groupName': groupName,
      'groupImage': groupImage,
    };
  }

  ChatModel copyWith({
    String? chatId,
    List<String>? participants,
    String? lastMessageId,
    DateTime? lastMessageTime,
    DateTime? createdAt,
    Map<String, DateTime>? lastSeen,
    bool? isGroupChat,
    String? groupName,
    String? groupImage,
  }) {
    return ChatModel(
      chatId: chatId ?? this.chatId,
      participants: participants ?? this.participants,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      isGroupChat: isGroupChat ?? this.isGroupChat,
      groupName: groupName ?? this.groupName,
      groupImage: groupImage ?? this.groupImage,
    );
  }
}
