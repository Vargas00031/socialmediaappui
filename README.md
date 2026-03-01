# 🎵 SoundSphere - Music Sharing Social Media App

A professional Flutter mobile application that functions as a music-based social media platform, similar to Spotify but simplified, where users can share music with each other and communicate through shared songs.

## 📱 Features

### 🔐 Authentication
- Email & Password registration/login
- Profile setup with username and profile picture
- Secure authentication with Firebase

### 🏠 Home Feed
- Scrollable list of shared songs from the community
- Like, comment, and share functionality
- Real-time updates with Firebase Firestore

### 🔍 Music Search
- Search songs using Spotify API
- Play 30-second previews
- Share songs directly to your feed or in messages

### 💬 Messaging System
- Real-time chat with other users
- Share songs in private messages
- Text and music message support

### 👤 User Profiles
- Display user information and bio
- Show shared music history
- Follow/unfollow functionality
- User statistics (followers, following, posts)

### 🎨 Modern UI Design
- Dark mode with Spotify-inspired theme
- Glassmorphism effects
- Smooth animations and transitions
- Responsive design for all screen sizes

## 🛠 Technology Stack

- **Flutter** - Cross-platform mobile development
- **Dart** - Programming language
- **Firebase** - Authentication and Firestore database
- **Spotify Web API** - Music search and metadata
- **Provider** - State management
- **Just Audio** - Audio playback functionality

## 📦 Dependencies

Key packages used in this project:

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # UI & Navigation
  cupertino_icons: ^1.0.8
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.0
  
  # State Management
  provider: ^6.1.1
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  
  # Spotify API
  spotify: ^0.13.0
  http: ^1.1.2
  
  # Audio Playback
  just_audio: ^0.9.40
  audio_session: ^0.1.16
  
  # Authentication & Security
  flutter_secure_storage: ^9.0.0
  url_launcher: ^6.2.4
  
  # Image Picker
  image_picker: ^1.0.4
  
  # Additional UI
  glassmorphism: ^3.0.0
  shimmer: ^3.0.0
  
  # Utilities
  intl: ^0.19.0
  uuid: ^4.3.3
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code
- Firebase project
- Spotify Developer account

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd soundsphere
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication (Email/Password)
   - Create Firestore database
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place config files in the appropriate directories

4. **Spotify API Setup**
   - Create a Spotify Developer account at [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)
   - Create a new app
   - Get your Client ID and Client Secret
   - Set redirect URI: `soundsphere://callback`
   - Update constants in `lib/core/constants.dart`

5. **Environment Configuration**
   - Update `lib/core/constants.dart` with your API keys:
   ```dart
   static const String spotifyClientId = 'YOUR_SPOTIFY_CLIENT_ID';
   static const String spotifyClientSecret = 'YOUR_SPOTIFY_CLIENT_SECRET';
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

## 📱 App Architecture

The app follows Clean Architecture principles with the following structure:

```
lib/
 ├── core/                 # Core app configuration
 │   ├── app_theme.dart   # App theme and colors
 │   ├── constants.dart   # App constants
 │   └── app_router.dart  # Navigation routes
 ├── models/              # Data models
 │   ├── user_model.dart
 │   ├── post_model.dart
 │   ├── message_model.dart
 │   └── track_model.dart
 ├── services/            # Business logic
 │   ├── auth_service.dart
 │   ├── database_service.dart
 │   ├── spotify_service.dart
 │   └── audio_service.dart
 ├── viewmodels/          # State management
 │   ├── auth_viewmodel.dart
 │   ├── home_viewmodel.dart
 │   ├── search_viewmodel.dart
 │   ├── messages_viewmodel.dart
 │   └── profile_viewmodel.dart
 ├── views/               # UI screens
 │   ├── auth/           # Authentication screens
 │   └── main/           # Main app screens
 ├── widgets/            # Reusable UI components
 └── main.dart          # App entry point
```

## 🔧 Configuration

### Firebase Configuration

1. **Authentication Setup**
   - Enable Email/Password sign-in method
   - Configure security rules as needed

2. **Firestore Database**
   - Create collections: `users`, `posts`, `messages`, `chats`
   - Set up security rules for data access

### Spotify API Configuration

1. **Scopes Required**
   - `user-read-private`
   - `user-read-email`
   - `user-read-playback-state`
   - `user-modify-playback-state`
   - `streaming`

2. **Redirect URI**
   - Add `soundsphere://callback` to your Spotify app settings

## 🎯 Key Features Implementation

### Authentication Flow
- User registration with email validation
- Secure login with Firebase Auth
- Profile management and updates
- Session persistence

### Music Sharing
- Spotify API integration for track search
- Track metadata retrieval (album art, artist info)
- Preview playback using just_audio
- Social sharing with captions

### Real-time Features
- Live feed updates with Firestore
- Real-time messaging system
- Online status tracking
- Push notifications (future enhancement)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 Future Enhancements

- [ ] Push notifications for new messages and interactions
- [ ] Music recommendation system using AI
- [ ] Group chats and music sharing
- [ ] Advanced audio controls and playlists
- [ ] Social features (stories, events)
- [ ] Analytics and user insights
- [ ] Premium features and subscriptions

## 🐛 Troubleshooting

### Common Issues

1. **Build Errors**
   - Run `flutter clean` then `flutter pub get`
   - Check for missing dependencies in pubspec.yaml

2. **Firebase Connection Issues**
   - Verify Firebase configuration files are properly placed
   - Check Firebase project settings and API keys

3. **Spotify API Issues**
   - Verify Client ID and Client Secret are correct
   - Check redirect URI configuration
   - Ensure proper scopes are requested

4. **Audio Playback Issues**
   - Check internet connection for streaming
   - Verify track preview URLs are valid
   - Test on different devices for compatibility

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation for common solutions

---

**Built with ❤️ using Flutter**
