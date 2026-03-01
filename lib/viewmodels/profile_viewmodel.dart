import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../services/database_service_demo.dart'; // Using demo version

class ProfileViewModel extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  UserModel? _user;
  List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  UserModel? get user => _user;
  List<PostModel> get posts => List.unmodifiable(_posts);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load user profile
  Future<void> loadUserProfile(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final user = await _databaseService.getUser(userId);
      _user = user;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load user profile');
    } finally {
      _setLoading(false);
    }
  }

  // Stream user profile
  Stream<UserModel?> streamUserProfile(String userId) {
    return _databaseService.streamUser(userId);
  }

  // Load user posts
  Future<void> loadUserPosts(String userId) async {
    _setLoading(true);

    try {
      final posts = await _databaseService.getUserPosts(userId);
      _posts = posts;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load user posts');
    } finally {
      _setLoading(false);
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    String? username,
    String? bio,
    String? profileImage,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (_user == null) return false;

      // Update user model
      final updatedUser = _user!.copyWith(
        username: username,
        bio: bio,
        profileImage: profileImage,
      );

      // Update in database
      final success = await _databaseService.updateUser(updatedUser);
      
      if (success) {
        _user = updatedUser;
        notifyListeners();
        return true;
      } else {
        _setError('Failed to update profile');
        return false;
      }
    } catch (e) {
      _setError('Failed to update profile');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Follow user
  Future<bool> followUser(String currentUserId, String targetUserId) async {
    try {
      final success = await _databaseService.followUser(currentUserId, targetUserId);
      
      if (success && _user != null) {
        // Update local user data
        final updatedUser = _user!.copyWith(
          following: [..._user!.following, targetUserId],
        );
        _user = updatedUser;
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      _setError('Failed to follow user');
      return false;
    }
  }

  // Unfollow user
  Future<bool> unfollowUser(String currentUserId, String targetUserId) async {
    try {
      final success = await _databaseService.unfollowUser(currentUserId, targetUserId);
      
      if (success && _user != null) {
        // Update local user data
        final updatedUser = _user!.copyWith(
          following: _user!.following.where((id) => id != targetUserId).toList(),
        );
        _user = updatedUser;
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      _setError('Failed to unfollow user');
      return false;
    }
  }

  // Like post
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

  // Delete post
  Future<bool> deletePost(String postId) async {
    try {
      // TODO: Implement post deletion in database service
      // For now, just remove from local list
      _posts.removeWhere((post) => post.postId == postId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete post');
      return false;
    }
  }

  // Refresh user data
  Future<void> refreshUserData(String userId) async {
    await loadUserProfile(userId);
    await loadUserPosts(userId);
  }

  // Check if current user follows target user
  bool isFollowing(String targetUserId) {
    return _user?.isFollowing(targetUserId) ?? false;
  }

  // Get user stats
  Map<String, int> getUserStats() {
    return {
      'followers': _user?.followersCount ?? 0,
      'following': _user?.followingCount ?? 0,
      'posts': _posts.length,
    };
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
