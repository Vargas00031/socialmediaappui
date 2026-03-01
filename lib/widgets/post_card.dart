import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final UserModel? user;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onProfileTap;

  const PostCard({
    Key? key,
    required this.post,
    this.user,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onProfileTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info and timestamp
          _buildHeader(context),
          
          // Track info
          _buildTrackInfo(context),
          
          // Caption
          if (post.caption.isNotEmpty) _buildCaption(context),
          
          // Actions
          _buildActions(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Profile picture
          GestureDetector(
            onTap: onProfileTap,
            child: CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.surfaceColor,
              backgroundImage: user?.profileImage.isNotEmpty == true
                  ? CachedNetworkImageProvider(user!.profileImage)
                  : null,
              child: user?.profileImage.isEmpty != false
                  ? Icon(
                      Icons.person,
                      color: AppTheme.secondaryTextColor,
                      size: 24,
                    )
                  : null,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Username and timestamp
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.username ?? 'Unknown User',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatTimestamp(post.timestamp),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          
          // More options
          IconButton(
            icon: Icon(
              Icons.more_horiz,
              color: AppTheme.secondaryTextColor,
            ),
            onPressed: _showMoreOptions,
          ),
        ],
      ),
    );
  }

  Widget _buildTrackInfo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Album cover
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppTheme.surfaceColor,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: post.track.albumCover.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: post.track.albumCover,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppTheme.surfaceColor,
                        child: Icon(
                          Icons.album,
                          color: AppTheme.secondaryTextColor,
                          size: 32,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppTheme.surfaceColor,
                        child: Icon(
                          Icons.album,
                          color: AppTheme.secondaryTextColor,
                          size: 32,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.album,
                      color: AppTheme.secondaryTextColor,
                      size: 32,
                    ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Track details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.track.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textColor,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  post.track.artist,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  post.track.album,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.play_circle_outline,
                      color: AppTheme.spotifyGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      post.track.durationFormatted,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.spotifyGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaption(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        post.caption,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppTheme.textColor,
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Like button
          _buildActionButton(
            context,
            icon: post.isLikedBy('current_user') // TODO: Get actual user ID
                ? Icons.favorite
                : Icons.favorite_border,
            label: '${post.likesCount}',
            isActive: post.isLikedBy('current_user'), // TODO: Get actual user ID
            onTap: onLike,
          ),
          
          const SizedBox(width: 24),
          
          // Comment button
          _buildActionButton(
            context,
            icon: Icons.chat_bubble_outline,
            label: '${post.commentsCount}',
            isActive: false,
            onTap: onComment,
          ),
          
          const SizedBox(width: 24),
          
          // Share button
          _buildActionButton(
            context,
            icon: Icons.share_outlined,
            label: '${post.shares}',
            isActive: false,
            onTap: onShare,
          ),
          
          const Spacer(),
          
          // Play button
          Container(
            decoration: BoxDecoration(
              color: AppTheme.spotifyGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.play_arrow,
                color: AppTheme.textColor,
              ),
              onPressed: _handlePlay,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            color: isActive ? AppTheme.spotifyGreen : AppTheme.secondaryTextColor,
            size: 20,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isActive ? AppTheme.spotifyGreen : AppTheme.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  void _showMoreOptions() {
    // TODO: Implement more options menu
  }

  void _handlePlay() {
    // TODO: Implement track playback
  }
}
