import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../core/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Stream to listen to authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Sign up with email and password
  Future<AuthResult> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      // Validate input
      if (!_isValidEmail(email)) {
        return AuthResult.error('Invalid email format');
      }
      if (!_isValidUsername(username)) {
        return AuthResult.error('Username must be 3-30 characters, letters, numbers, and underscores only');
      }
      if (password.length < 6) {
        return AuthResult.error('Password must be at least 6 characters');
      }

      // Check if username is already taken
      final usernameExists = await _checkUsernameExists(username);
      if (usernameExists) {
        return AuthResult.error('Username is already taken');
      }

      // Create user with email and password
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user;
      if (user == null) {
        return AuthResult.error('Failed to create user account');
      }

      // Create user profile in Firestore
      final userProfile = UserModel(
        uid: user.uid,
        username: username,
        email: email,
        profileImage: AppConstants.defaultProfileImage,
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
        isOnline: true,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(userProfile.toMap());

      // Save user data locally
      await _saveUserLocally(userProfile);

      return AuthResult.success(userProfile);
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_getFirebaseErrorMessage(e));
    } catch (e) {
      return AuthResult.error(AppConstants.genericErrorMessage);
    }
  }

  // Sign in with email and password
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Validate input
      if (!_isValidEmail(email)) {
        return AuthResult.error('Invalid email format');
      }
      if (password.isEmpty) {
        return AuthResult.error('Password is required');
      }

      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user;
      if (user == null) {
        return AuthResult.error('Failed to sign in');
      }

      // Get user profile from Firestore
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        return AuthResult.error('User profile not found');
      }

      final userProfile = UserModel.fromMap(userDoc.data()!);

      // Update last active status
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update({
        'lastActive': DateTime.now(),
        'isOnline': true,
      });

      // Save user data locally
      await _saveUserLocally(userProfile);

      return AuthResult.success(userProfile);
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_getFirebaseErrorMessage(e));
    } catch (e) {
      return AuthResult.error(AppConstants.genericErrorMessage);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      // Update online status
      final userId = currentUserId;
      if (userId != null) {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(userId)
            .update({
          'isOnline': false,
          'lastActive': DateTime.now(),
        });
      }

      // Sign out from Firebase
      await _auth.signOut();

      // Clear local storage
      await _clearLocalStorage();
    } catch (e) {
      // Even if updating Firestore fails, we should still sign out
      await _auth.signOut();
      await _clearLocalStorage();
    }
  }

  // Reset password
  Future<AuthResult> resetPassword(String email) async {
    try {
      if (!_isValidEmail(email)) {
        return AuthResult.error('Invalid email format');
      }

      await _auth.sendPasswordResetEmail(email: email);
      return AuthResult.success(null);
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_getFirebaseErrorMessage(e));
    } catch (e) {
      return AuthResult.error(AppConstants.genericErrorMessage);
    }
  }

  // Update user profile
  Future<AuthResult> updateProfile({
    String? username,
    String? bio,
    String? profileImage,
  }) async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        return AuthResult.error('User not authenticated');
      }

      Map<String, dynamic> updateData = {};

      if (username != null && username.isNotEmpty) {
        if (!_isValidUsername(username)) {
          return AuthResult.error('Invalid username format');
        }

        // Check if username is already taken (by another user)
        final usernameExists = await _checkUsernameExists(username, excludeUserId: userId);
        if (usernameExists) {
          return AuthResult.error('Username is already taken');
        }

        updateData['username'] = username;
      }

      if (bio != null) {
        if (bio.length > AppConstants.maxBioLength) {
          return AuthResult.error('Bio is too long');
        }
        updateData['bio'] = bio;
      }

      if (profileImage != null) {
        updateData['profileImage'] = profileImage;
      }

      if (updateData.isEmpty) {
        return AuthResult.success(null);
      }

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update(updateData);

      // Get updated user profile
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      final updatedProfile = UserModel.fromMap(userDoc.data()!);
      await _saveUserLocally(updatedProfile);

      return AuthResult.success(updatedProfile);
    } catch (e) {
      return AuthResult.error(AppConstants.genericErrorMessage);
    }
  }

  // Get user profile from cache or Firestore
  Future<UserModel?> getUserProfile() async {
    try {
      final userId = currentUserId;
      if (userId == null) return null;

      // Try to get from local storage first
      final userProfileJson = await _storage.read(key: AppConstants.userProfileKey);
      if (userProfileJson != null) {
        return UserModel.fromMap(json.decode(userProfileJson));
      }

      // Get from Firestore
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final userProfile = UserModel.fromMap(userDoc.data()!);
        await _saveUserLocally(userProfile);
        return userProfile;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Private helper methods
  bool _isValidEmail(String email) {
    return RegExp(AppConstants.emailRegex).hasMatch(email);
  }

  bool _isValidUsername(String username) {
    return RegExp(AppConstants.usernameRegex).hasMatch(username);
  }

  Future<bool> _checkUsernameExists(String username, {String? excludeUserId}) async {
    final query = await _firestore
        .collection(AppConstants.usersCollection)
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return false;

    if (excludeUserId != null) {
      return query.docs.first.id != excludeUserId;
    }

    return true;
  }

  Future<void> _saveUserLocally(UserModel userProfile) async {
    await _storage.write(
      key: AppConstants.userProfileKey,
      value: json.encode(userProfile.toMap()),
    );
  }

  Future<void> _clearLocalStorage() async {
    await _storage.delete(key: AppConstants.userProfileKey);
    await _storage.delete(key: AppConstants.authTokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
  }

  String _getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'user-not-found':
        return 'No user found for this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      default:
        return AppConstants.authErrorMessage;
    }
  }
}

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? error;

  AuthResult.success(this.user) : success = true, error = null;
  AuthResult.error(this.error) : success = false, user = null;
}
