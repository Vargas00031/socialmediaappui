import 'package:flutter/material.dart';
import '../models/user_model.dart';
// import '../services/auth_service.dart'; // Temporarily disabled

class AuthViewModel extends ChangeNotifier {
  // final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  // Stream to listen to auth state changes
  Stream<UserModel?> get authStateChanges {
    // TODO: Implement when Firebase is ready
    return Stream.value(null);
  }

  // Initialize auth state
  Future<void> initializeAuth() async {
    _setLoading(true);
    try {
      // TODO: Implement when Firebase is ready
      // _currentUser = await _authService.getUserProfile();
      notifyListeners();
    } catch (e) {
      _setError('Failed to initialize authentication');
    } finally {
      _setLoading(false);
    }
  }

  // Sign up
  Future<AuthResult> signUp({
    required String email,
    required String username,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // TODO: Implement when Firebase is ready
      // final result = await _authService.signUp(
      //   email: email,
      //   username: username,
      //   password: password,
      // );

      // For demo purposes, create a mock user
      final mockUser = UserModel(
        uid: 'demo_user',
        username: username,
        email: email,
        profileImage: 'assets/images/default_profile.png',
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
        isOnline: true,
      );

      _currentUser = mockUser;
      notifyListeners();
      return AuthResult.success(mockUser);
    } catch (e) {
      _setError('Registration failed');
      return AuthResult.error('Registration failed');
    } finally {
      _setLoading(false);
    }
  }

  // Sign in
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // TODO: Implement when Firebase is ready
      // final result = await _authService.signIn(
      //   email: email,
      //   password: password,
      // );

      // For demo purposes, create a mock user
      final mockUser = UserModel(
        uid: 'demo_user',
        username: email.split('@')[0],
        email: email,
        profileImage: 'assets/images/default_profile.png',
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
        isOnline: true,
      );

      _currentUser = mockUser;
      notifyListeners();
      return AuthResult.success(mockUser);
    } catch (e) {
      _setError('Sign in failed');
      return AuthResult.error('Sign in failed');
    } finally {
      _setLoading(false);
    }
  }

  // Sign out
  Future<void> signOut() async {
    _setLoading(true);
    try {
      // TODO: Implement when Firebase is ready
      // await _authService.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _setError('Sign out failed');
    } finally {
      _setLoading(false);
    }
  }

  // Reset password
  Future<AuthResult> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      // TODO: Implement when Firebase is ready
      // final result = await _authService.resetPassword(email);
      return AuthResult.success(null);
    } catch (e) {
      _setError('Password reset failed');
      return AuthResult.error('Password reset failed');
    } finally {
      _setLoading(false);
    }
  }

  // Update profile
  Future<AuthResult> updateProfile({
    String? username,
    String? bio,
    String? profileImage,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // TODO: Implement when Firebase is ready
      // final result = await _authService.updateProfile(
      //   username: username,
      //   bio: bio,
      //   profileImage: profileImage,
      // );

      // For demo purposes, update local user
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(
          username: username,
          bio: bio,
          profileImage: profileImage,
        );
        notifyListeners();
      }

      return AuthResult.success(_currentUser);
    } catch (e) {
      _setError('Profile update failed');
      return AuthResult.error('Profile update failed');
    } finally {
      _setLoading(false);
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    try {
      // TODO: Implement when Firebase is ready
      // _currentUser = await _authService.getUserProfile();
      notifyListeners();
    } catch (e) {
      // Handle error silently
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? error;

  AuthResult.success(this.user) : success = true, error = null;
  AuthResult.error(this.error) : success = false, user = null;
}
