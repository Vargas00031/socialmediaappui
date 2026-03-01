# 🚀 SoundSphere Setup Guide

This comprehensive guide will help you set up the SoundSphere music sharing social media app from scratch.

## 📋 Prerequisites

### Required Software
- **Flutter SDK** (3.11.0 or higher)
- **Dart SDK** (included with Flutter)
- **Android Studio** or **VS Code** with Flutter extensions
- **Git** for version control

### Required Accounts
- **Firebase Account** (Google account)
- **Spotify Developer Account**
- **Google Play Developer Account** (for publishing, optional)

## 🛠 Step-by-Step Setup

### Step 1: Environment Setup

1. **Install Flutter**
   ```bash
   # Download Flutter from https://flutter.dev/docs/get-started/install
   # Extract and add to PATH
   
   flutter doctor
   ```
   
2. **Verify Installation**
   ```bash
   flutter --version
   dart --version
   ```

### Step 2: Project Setup

1. **Clone or Create Project**
   ```bash
   # If cloning from repository
   git clone <repository-url>
   cd soundsphere
   
   # Or if starting fresh
   flutter create soundsphere
   cd soundsphere
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Verify Dependencies**
   ```bash
   flutter pub deps
   ```

### Step 3: Firebase Configuration

#### 3.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: "SoundSphere"
4. Enable Google Analytics (optional)
5. Click "Create project"

#### 3.2 Configure Authentication

1. In Firebase Console, go to "Authentication"
2. Click "Get started"
3. Enable "Email/Password" sign-in method
4. Save settings

#### 3.3 Setup Firestore Database

1. Go to "Firestore Database" in Firebase Console
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select a location near your users
5. Click "Create"

#### 3.4 Add Firebase to Flutter App

1. In Firebase Console, click "Add app"
2. Choose Android icon
3. Enter package name: `com.vargasact1.soundsphere`
4. Download `google-services.json`
5. Place it in `android/app/google-services.json`

6. For iOS (if developing for iOS):
   - Click iOS icon
   - Enter bundle ID: `com.vargasact1.soundsphere`
   - Download `GoogleService-Info.plist`
   - Place it in `ios/Runner/GoogleService-Info.plist`

#### 3.5 Configure Android

1. Add to `android/build.gradle`:
   ```gradle
   buildscript {
       dependencies {
           // Add this line
           classpath 'com.google.gms:google-services:4.3.15'
       }
   }
   ```

2. Add to `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

### Step 4: Spotify API Configuration

#### 4.1 Create Spotify Developer Account

1. Go to [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)
2. Log in with your Spotify account
3. Accept terms and conditions

#### 4.2 Create Spotify App

1. Click "Create app"
2. Enter app name: "SoundSphere"
3. Enter app description: "Music sharing social media app"
4. Enter website URL (can be placeholder)
5. Check "I understand and agree..."
6. Click "Create"

#### 4.3 Configure App Settings

1. Note your **Client ID** and **Client Secret**
2. Click "Edit Settings"
3. Add redirect URI: `soundsphere://callback`
4. Save settings

#### 4.4 Update App Constants

1. Open `lib/core/constants.dart`
2. Update these values:
   ```dart
   static const String spotifyClientId = 'YOUR_SPOTIFY_CLIENT_ID';
   static const String spotifyClientSecret = 'YOUR_SPOTIFY_CLIENT_SECRET';
   ```

### Step 5: Environment Configuration

#### 5.1 Create Environment Files

1. Create `android/app/src/main/AndroidManifest.xml` updates:
   ```xml
   <intent-filter>
       <action android:name="android.intent.action.VIEW" />
       <category android:name="android.intent.category.DEFAULT" />
       <category android:name="android.intent.category.BROWSABLE" />
       <data android:scheme="soundsphere" />
   </intent-filter>
   ```

#### 5.2 Update Configuration

1. Review and update all constants in `lib/core/constants.dart`
2. Ensure all API endpoints and configurations are correct

### Step 6: Database Setup

#### 6.1 Firestore Collections

Create these collections in Firestore:

1. **users** collection:
   ```javascript
   // Sample document structure
   {
     uid: "user123",
     username: "john_doe",
     email: "john@example.com",
     profileImage: "https://...",
     bio: "Music lover!",
     followers: ["user456", "user789"],
     following: ["user123", "user456"],
     createdAt: timestamp,
     lastActive: timestamp,
     isOnline: true
   }
   ```

2. **posts** collection:
   ```javascript
   // Sample document structure
   {
     postId: "post123",
     userId: "user123",
     track: {
       id: "track123",
       name: "Song Title",
       artist: "Artist Name",
       album: "Album Name",
       albumCover: "https://...",
       previewUrl: "https://...",
       durationMs: 180000
     },
     caption: "Love this song!",
     timestamp: timestamp,
     likes: ["user456", "user789"],
     shares: 5,
     isPrivate: false
   }
   ```

3. **messages** collection:
   ```javascript
   // Sample document structure
   {
     messageId: "msg123",
     chatId: "chat123",
     senderId: "user123",
     receiverId: "user456",
     messageType: "music",
     content: "Check out this song!",
     trackData: { /* track object */ },
     timestamp: timestamp,
     isRead: false
   }
   ```

4. **chats** collection:
   ```javascript
   // Sample document structure
   {
     chatId: "chat123",
     participants: ["user123", "user456"],
     lastMessageId: "msg123",
     lastMessageTime: timestamp,
     createdAt: timestamp,
     isGroupChat: false
   }
   ```

#### 6.2 Security Rules

Apply these security rules in Firestore:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null;
    }
    
    // Posts can be read by anyone, written by authenticated users
    match /posts/{postId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Messages and chats - participants only
    match /messages/{messageId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participants;
    }
    
    match /chats/{chatId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participants;
    }
  }
}
```

### Step 7: Testing the App

#### 7.1 Run the App

```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For web (if configured)
flutter run -d web
```

#### 7.2 Test Core Features

1. **Authentication**
   - User registration
   - Login/logout
   - Profile updates

2. **Music Search**
   - Search for songs
   - Play previews
   - Share tracks

3. **Social Features**
   - Create posts
   - Like/comment
   - Send messages

4. **Profile Management**
   - View profiles
   - Follow users
   - Update bio

### Step 8: Debugging Common Issues

#### 8.1 Build Issues

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run

# Check for issues
flutter doctor
flutter analyze
```

#### 8.2 Firebase Issues

1. **Authentication not working**
   - Check Firebase configuration files
   - Verify API keys in constants
   - Check Firebase console settings

2. **Firestore connection issues**
   - Verify database rules
   - Check network connectivity
   - Review collection names

#### 8.3 Spotify API Issues

1. **Authentication failures**
   - Verify Client ID and Secret
   - Check redirect URI
   - Ensure scopes are correct

2. **Search not working**
   - Check API rate limits
   - Verify network connectivity
   - Review API endpoints

#### 8.4 Audio Playback Issues

1. **Preview not playing**
   - Check internet connection
   - Verify preview URLs
   - Test on different devices

2. **Audio service errors**
   - Check permissions
   - Verify audio session setup
   - Review audio service configuration

### Step 9: Production Preparation

#### 9.1 Build Release APK

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

#### 9.2 App Store Preparation

1. **Android**
   - Generate signed APK/AAB
   - Create Google Play Console account
   - Upload app and prepare listing

2. **iOS**
   - Configure Xcode project
   - Create App Store Connect account
   - Upload app and prepare listing

#### 9.3 Final Checks

- [ ] All API keys are properly configured
- [ ] Database security rules are in place
- [ ] App icons and splash screens are set
- [ ] Privacy policy and terms of service are ready
- [ ] Testing on multiple devices completed

## 🆘 Troubleshooting FAQ

### Q: App crashes on startup
**A:** Check Firebase initialization and ensure all required plugins are properly configured.

### Q: Spotify authentication fails
**A:** Verify Client ID, Secret, and redirect URI. Ensure the app is properly registered in Spotify Developer Dashboard.

### Q: Audio playback doesn't work
**A:** Check internet connection, verify preview URLs, and ensure audio permissions are granted.

### Q: Firestore operations fail
**A:** Review security rules, check authentication state, and verify collection/document structure.

### Q: Build errors on Android
**A:** Run `flutter clean`, update Gradle, and check Android manifest configuration.

## 📞 Additional Support

For additional help:
1. Check the [Flutter documentation](https://docs.flutter.dev/)
2. Review [Firebase documentation](https://firebase.google.com/docs)
3. Consult [Spotify API documentation](https://developer.spotify.com/documentation/)
4. Create an issue in the project repository

---

**Happy coding! 🎵**
