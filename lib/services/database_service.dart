import 'dart:async';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Temporarily disabled
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../models/message_model.dart';
import '../models/track_model.dart';
import '../core/constants.dart';

class DatabaseService {
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance; // Temporarily disabled
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // User operations
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      return doc.exists ? UserModel.fromMap(doc.data()!) : null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update(user.toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  Stream<UserModel?> streamUser(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromMap(doc.data()!) : null);
  }

  // Post operations
  Future<String> createPost({
    required String userId,
    required TrackModel track,
    required String caption,
    bool isPrivate = false,
  }) async {
    try {
      final postId = _firestore.collection(AppConstants.postsCollection).doc().id;
      final post = PostModel(
        postId: postId,
        userId: userId,
        track: track,
        caption: caption,
        timestamp: DateTime.now(),
        isPrivate: isPrivate,
      );

      await _firestore
          .collection(AppConstants.postsCollection)
          .doc(postId)
          .set(post.toMap());

      return postId;
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  Future<List<PostModel>> getFeedPosts({
    String? lastPostId,
    int limit = AppConstants.defaultPageSize,
  }) async {
    try {
      Query query = _firestore
          .collection(AppConstants.postsCollection)
          .where('isPrivate', isEqualTo: false)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (lastPostId != null) {
        final lastDoc = await _firestore
            .collection(AppConstants.postsCollection)
            .doc(lastPostId)
            .get();
        query = query.startAfterDocument(lastDoc);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => PostModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<PostModel>> getUserPosts(String userId, {int limit = 20}) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.postsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => PostModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> likePost(String postId, String userId) async {
    try {
      final postRef = _firestore.collection(AppConstants.postsCollection).doc(postId);
      
      await _firestore.runTransaction((transaction) async {
        final doc = await transaction.get(postRef);
        if (!doc.exists) throw Exception('Post not found');

        final post = PostModel.fromMap(doc.data()!);
        final likes = List<String>.from(post.likes);
        
        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }

        transaction.update(postRef, {'likes': likes});
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addComment(String postId, CommentModel comment) async {
    try {
      await _firestore
          .collection(AppConstants.postsCollection)
          .doc(postId)
          .update({
        'comments': FieldValue.arrayUnion([comment.toMap()])
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Stream<List<PostModel>> streamFeedPosts() {
    return _firestore
        .collection(AppConstants.postsCollection)
        .where('isPrivate', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .limit(AppConstants.defaultPageSize)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data()))
            .toList());
  }

  // Chat operations
  Future<String> createChat(String userId1, String userId2) async {
    try {
      // Check if chat already exists
      final existingChat = await _findExistingChat(userId1, userId2);
      if (existingChat != null) {
        return existingChat;
      }

      final chatId = _firestore.collection(AppConstants.chatsCollection).doc().id;
      final chat = ChatModel(
        chatId: chatId,
        participants: [userId1, userId2],
        createdAt: DateTime.now(),
        lastMessageTime: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .set(chat.toMap());

      return chatId;
    } catch (e) {
      throw Exception('Failed to create chat: $e');
    }
  }

  Future<String?> _findExistingChat(String userId1, String userId2) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('participants', arrayContains: userId1)
          .get();

      for (final doc in snapshot.docs) {
        final chat = ChatModel.fromMap(doc.data());
        if (chat.participants.contains(userId2) && !chat.isGroupChat) {
          return chat.chatId;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<ChatModel>> getUserChats(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('participants', arrayContains: userId)
          .orderBy('lastMessageTime', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ChatModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Stream<List<ChatModel>> streamUserChats(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatModel.fromMap(doc.data()))
            .toList());
  }

  Future<String> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required MessageType messageType,
    required String content,
    TrackModel? trackData,
    String? replyToMessageId,
  }) async {
    try {
      final messageId = _firestore.collection(AppConstants.messagesCollection).doc().id;
      final message = MessageModel(
        messageId: messageId,
        chatId: chatId,
        senderId: senderId,
        receiverId: receiverId,
        messageType: messageType,
        content: content,
        trackData: trackData,
        timestamp: DateTime.now(),
        replyToMessageId: replyToMessageId,
      );

      await _firestore
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .set(message.toMap());

      // Update chat's last message info
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({
        'lastMessageId': messageId,
        'lastMessageTime': DateTime.now(),
      });

      return messageId;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  Stream<List<MessageModel>> streamChatMessages(String chatId) {
    return _firestore
        .collection(AppConstants.messagesCollection)
        .where('chatId', isEqualTo: chatId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data()))
            .toList());
  }

  Future<bool> markMessageAsRead(String messageId, String userId) async {
    try {
      await _firestore
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .update({'isRead': true});

      // Update last seen in chat
      final messageDoc = await _firestore
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .get();

      if (messageDoc.exists) {
        final message = MessageModel.fromMap(messageDoc.data()!);
        await _firestore
            .collection(AppConstants.chatsCollection)
            .doc(message.chatId)
            .update({
          'lastSeen.$userId': DateTime.now(),
        });
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Follow operations
  Future<bool> followUser(String currentUserId, String targetUserId) async {
    try {
      final batch = _firestore.batch();

      // Add to current user's following
      final currentUserRef = _firestore.collection(AppConstants.usersCollection).doc(currentUserId);
      batch.update(currentUserRef, {
        'following': FieldValue.arrayUnion([targetUserId])
      });

      // Add to target user's followers
      final targetUserRef = _firestore.collection(AppConstants.usersCollection).doc(targetUserId);
      batch.update(targetUserRef, {
        'followers': FieldValue.arrayUnion([currentUserId])
      });

      await batch.commit();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> unfollowUser(String currentUserId, String targetUserId) async {
    try {
      final batch = _firestore.batch();

      // Remove from current user's following
      final currentUserRef = _firestore.collection(AppConstants.usersCollection).doc(currentUserId);
      batch.update(currentUserRef, {
        'following': FieldValue.arrayRemove([targetUserId])
      });

      // Remove from target user's followers
      final targetUserRef = _firestore.collection(AppConstants.usersCollection).doc(targetUserId);
      batch.update(targetUserRef, {
        'followers': FieldValue.arrayRemove([currentUserId])
      });

      await batch.commit();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Search operations
  Future<List<UserModel>> searchUsers(String query, {int limit = 20}) async {
    try {
      if (query.trim().isEmpty) return [];

      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('username', isGreaterThanOrEqualTo: query)
          .where('username', isLessThanOrEqualTo: query + '\uf8ff')
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Utility methods
  Future<void> updateUserOnlineStatus(String userId, bool isOnline) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'isOnline': isOnline,
        'lastActive': DateTime.now(),
      });
    } catch (e) {
      // Handle error silently
    }
  }
}
