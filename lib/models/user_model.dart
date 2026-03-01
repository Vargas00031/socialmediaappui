class UserModel {
  final String uid;
  final String username;
  final String email;
  final String profileImage;
  final String bio;
  final List<String> followers;
  final List<String> following;
  final DateTime createdAt;
  final DateTime lastActive;
  final bool isOnline;
  final String? spotifyUserId;
  final String? spotifyAccessToken;

  UserModel({
    required this.uid,
    required this.username,
    required this.email,
    required this.profileImage,
    this.bio = '',
    this.followers = const [],
    this.following = const [],
    required this.createdAt,
    required this.lastActive,
    this.isOnline = false,
    this.spotifyUserId,
    this.spotifyAccessToken,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'] ?? '',
      bio: map['bio'] ?? '',
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
      lastActive: map['lastActive']?.toDate() ?? DateTime.now(),
      isOnline: map['isOnline'] ?? false,
      spotifyUserId: map['spotifyUserId'],
      spotifyAccessToken: map['spotifyAccessToken'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'profileImage': profileImage,
      'bio': bio,
      'followers': followers,
      'following': following,
      'createdAt': createdAt,
      'lastActive': lastActive,
      'isOnline': isOnline,
      'spotifyUserId': spotifyUserId,
      'spotifyAccessToken': spotifyAccessToken,
    };
  }

  UserModel copyWith({
    String? uid,
    String? username,
    String? email,
    String? profileImage,
    String? bio,
    List<String>? followers,
    List<String>? following,
    DateTime? createdAt,
    DateTime? lastActive,
    bool? isOnline,
    String? spotifyUserId,
    String? spotifyAccessToken,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      isOnline: isOnline ?? this.isOnline,
      spotifyUserId: spotifyUserId ?? this.spotifyUserId,
      spotifyAccessToken: spotifyAccessToken ?? this.spotifyAccessToken,
    );
  }

  int get followersCount => followers.length;
  int get followingCount => following.length;

  bool isFollowing(String userId) => following.contains(userId);
  bool isFollowedBy(String userId) => followers.contains(userId);
}
