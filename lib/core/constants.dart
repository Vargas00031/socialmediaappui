class AppConstants {
  // App Info
  static const String appName = 'SoundSphere';
  static const String appVersion = '1.0.0';

  // Spotify API
  static const String spotifyClientId = 'YOUR_SPOTIFY_CLIENT_ID';
  static const String spotifyClientSecret = 'YOUR_SPOTIFY_CLIENT_SECRET';
  static const String spotifyRedirectUri = 'soundsphere://callback';
  static const String spotifyScope = 'user-read-private user-read-email user-read-playback-state user-modify-playback-state streaming';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String postsCollection = 'posts';
  static const String messagesCollection = 'messages';
  static const String chatsCollection = 'chats';

  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String userProfileKey = 'user_profile';

  // Asset Paths
  static const String defaultProfileImage = 'assets/images/default_profile.png';
  static const String appLogo = 'assets/icons/app_logo.png';

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double defaultElevation = 4.0;
  static const double bottomNavHeight = 60.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Pagination
  static const int defaultPageSize = 20;
  static const int searchLimit = 50;

  // Character Limits
  static const int maxCaptionLength = 300;
  static const int maxBioLength = 150;
  static const int maxUsernameLength = 30;

  // Regex Patterns
  static const String emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String usernameRegex = r'^[a-zA-Z0-9_]{3,30}$';

  // Error Messages
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  static const String networkErrorMessage = 'Please check your internet connection.';
  static const String authErrorMessage = 'Authentication failed. Please try again.';
  static const String spotifyAuthErrorMessage = 'Spotify authentication failed. Please try again.';
}
