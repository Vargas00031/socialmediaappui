import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../models/track_model.dart';
import '../services/database_service_demo.dart'; // Using demo version

class MessagesViewModel extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<ChatModel> _chats = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<ChatModel> get chats => List.unmodifiable(_chats);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load user chats
  Future<void> loadUserChats(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final chats = await _databaseService.getUserChats(userId);
      _chats = chats;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load conversations');
    } finally {
      _setLoading(false);
    }
  }

  // Stream user chats
  Stream<List<ChatModel>> streamUserChats(String userId) {
    return _databaseService.streamUserChats(userId);
  }

  // Create new chat
  Future<String?> createChat(String currentUserId, String otherUserId) async {
    try {
      final chatId = await _databaseService.createChat(currentUserId, otherUserId);
      
      // Refresh chats list
      await loadUserChats(currentUserId);
      
      return chatId;
    } catch (e) {
      _setError('Failed to create conversation');
      return null;
    }
  }

  // Send message
  Future<String?> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required MessageType messageType,
    required String content,
    TrackModel? trackData,
  }) async {
    try {
      final messageId = await _databaseService.sendMessage(
        chatId: chatId,
        senderId: senderId,
        receiverId: receiverId,
        messageType: messageType,
        content: content,
        trackData: trackData,
      );

      // Refresh chats to update last message info
      await loadUserChats(senderId);

      return messageId;
    } catch (e) {
      _setError('Failed to send message');
      return null;
    }
  }

  // Delete chat
  Future<bool> deleteChat(String chatId, String userId) async {
    try {
      // TODO: Implement chat deletion in database service
      // For now, just remove from local list
      _chats.removeWhere((chat) => chat.chatId == chatId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete conversation');
      return false;
    }
  }

  // Mark message as read
  Future<void> markMessageAsRead(String messageId, String userId) async {
    try {
      await _databaseService.markMessageAsRead(messageId, userId);
    } catch (e) {
      // Handle error silently
    }
  }

  // Get unread message count
  int getUnreadCount(String userId) {
    // TODO: Implement unread count logic
    return 0;
  }

  // Search chats
  List<ChatModel> searchChats(String query) {
    if (query.trim().isEmpty) {
      return _chats;
    }

    return _chats.where((chat) {
      // TODO: Implement search logic with user names
      return false;
    }).toList();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
