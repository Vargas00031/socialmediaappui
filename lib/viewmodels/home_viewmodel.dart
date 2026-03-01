import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/database_service_demo.dart'; // Using demo version

class HomeViewModel extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<PostModel> _posts = [];
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;
  String? _lastPostId;

  // Getters
  List<PostModel> get posts => List.unmodifiable(_posts);
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String? get error => _error;

  // Load initial feed posts
  Future<void> loadFeedPosts(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final posts = await _databaseService.getFeedPosts(limit: 10);
      _posts = posts;
      _lastPostId = posts.isNotEmpty ? posts.last.postId : null;
      _hasMore = posts.length >= 10;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load feed posts');
    } finally {
      _setLoading(false);
    }
  }

  // Load more posts (pagination)
  Future<void> loadMorePosts(String userId) async {
    if (_isLoading || !_hasMore) return;

    _setLoading(true);

    try {
      final posts = await _databaseService.getFeedPosts(
        lastPostId: _lastPostId,
        limit: 10,
      );
      
      if (posts.isNotEmpty) {
        _posts.addAll(posts);
        _lastPostId = posts.last.postId;
        _hasMore = posts.length >= 10;
      } else {
        _hasMore = false;
      }
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to load more posts');
    } finally {
      _setLoading(false);
    }
  }

  // Refresh feed
  Future<void> refreshFeed(String userId) async {
    _lastPostId = null;
    await loadFeedPosts(userId);
  }

  // Like a post
  Future<void> likePost(String postId, String userId) async {
    try {
      // Update local state immediately for better UX
      final postIndex = _posts.indexWhere((post) => post.postId == postId);
      if (postIndex != -1) {
        final post = _posts[postIndex];
        final likes = List<String>.from(post.likes);
        
        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }
        
        _posts[postIndex] = post.copyWith(likes: likes);
        notifyListeners();
      }

      // Update in database
      final success = await _databaseService.likePost(postId, userId);
      
      // If failed, revert local change
      if (!success && postIndex != -1) {
        final post = _posts[postIndex];
        final likes = List<String>.from(post.likes);
        
        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }
        
        _posts[postIndex] = post.copyWith(likes: likes);
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to like post');
    }
  }

  // Add a new post
  void addNewPost(PostModel post) {
    _posts.insert(0, post);
    notifyListeners();
  }

  // Remove a post
  void removePost(String postId) {
    _posts.removeWhere((post) => post.postId == postId);
    notifyListeners();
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
