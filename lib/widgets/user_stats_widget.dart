import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';

class UserStatsWidget extends StatelessWidget {
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;
  final VoidCallback? onPostsTap;

  const UserStatsWidget({
    Key? key,
    required this.followersCount,
    required this.followingCount,
    required this.postsCount,
    this.onFollowersTap,
    this.onFollowingTap,
    this.onPostsTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        border: Border.all(
          color: AppTheme.surfaceColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Followers
          _buildStatItem(
            context,
            count: followersCount,
            label: 'Followers',
            onTap: onFollowersTap,
          ),
          
          // Vertical divider
          Container(
            width: 1,
            height: 40,
            color: AppTheme.surfaceColor,
          ),
          
          // Following
          _buildStatItem(
            context,
            count: followingCount,
            label: 'Following',
            onTap: onFollowingTap,
          ),
          
          // Vertical divider
          Container(
            width: 1,
            height: 40,
            color: AppTheme.surfaceColor,
          ),
          
          // Posts
          _buildStatItem(
            context,
            count: postsCount,
            label: 'Posts',
            onTap: onPostsTap,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required int count,
    required String label,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            _formatCount(count),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.secondaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    } else {
      return count.toString();
    }
  }
}
