import 'track_model.dart';
import 'user_model.dart';

class PostModel {
  final String postId;
  final String userId;
  final TrackModel track;
  final String caption;
  final DateTime timestamp;
  final List<String> likes;
  final List<CommentModel> comments;
  final int shares;
  final bool isPrivate;

  PostModel({
    required this.postId,
    required this.userId,
    required this.track,
    required this.caption,
    required this.timestamp,
    this.likes = const [],
    this.comments = const [],
    this.shares = 0,
    this.isPrivate = false,
  });

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      postId: map['postId'] ?? '',
      userId: map['userId'] ?? '',
      track: TrackModel.fromMap(map['track'] ?? {}),
      caption: map['caption'] ?? '',
      timestamp: map['timestamp']?.toDate() ?? DateTime.now(),
      likes: List<String>.from(map['likes'] ?? []),
      comments: (map['comments'] as List?)
          ?.map((comment) => CommentModel.fromMap(comment))
          .toList() ?? [],
      shares: map['shares'] ?? 0,
      isPrivate: map['isPrivate'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'userId': userId,
      'track': track.toMap(),
      'caption': caption,
      'timestamp': timestamp,
      'likes': likes,
      'comments': comments.map((comment) => comment.toMap()).toList(),
      'shares': shares,
      'isPrivate': isPrivate,
    };
  }

  PostModel copyWith({
    String? postId,
    String? userId,
    TrackModel? track,
    String? caption,
    DateTime? timestamp,
    List<String>? likes,
    List<CommentModel>? comments,
    int? shares,
    bool? isPrivate,
  }) {
    return PostModel(
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      track: track ?? this.track,
      caption: caption ?? this.caption,
      timestamp: timestamp ?? this.timestamp,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      isPrivate: isPrivate ?? this.isPrivate,
    );
  }

  int get likesCount => likes.length;
  int get commentsCount => comments.length;

  bool isLikedBy(String userId) => likes.contains(userId);
}

class CommentModel {
  final String commentId;
  final String userId;
  final String username;
  final String userProfileImage;
  final String content;
  final DateTime timestamp;
  final List<String> likes;

  CommentModel({
    required this.commentId,
    required this.userId,
    required this.username,
    required this.userProfileImage,
    required this.content,
    required this.timestamp,
    this.likes = const [],
  });

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      commentId: map['commentId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userProfileImage: map['userProfileImage'] ?? '',
      content: map['content'] ?? '',
      timestamp: map['timestamp']?.toDate() ?? DateTime.now(),
      likes: List<String>.from(map['likes'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'commentId': commentId,
      'userId': userId,
      'username': username,
      'userProfileImage': userProfileImage,
      'content': content,
      'timestamp': timestamp,
      'likes': likes,
    };
  }

  CommentModel copyWith({
    String? commentId,
    String? userId,
    String? username,
    String? userProfileImage,
    String? content,
    DateTime? timestamp,
    List<String>? likes,
  }) {
    return CommentModel(
      commentId: commentId ?? this.commentId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      likes: likes ?? this.likes,
    );
  }

  int get likesCount => likes.length;
  bool isLikedBy(String userId) => likes.contains(userId);
}
