import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class ChatListItem extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final UserModel? otherUser;
  final MessageModel? lastMessage;

  const ChatListItem({
    Key? key,
    required this.chat,
    this.onTap,
    this.onDelete,
    this.otherUser,
    this.lastMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Profile picture
              CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.surfaceColor,
                backgroundImage: otherUser?.profileImage.isNotEmpty == true
                    ? CachedNetworkImageProvider(otherUser!.profileImage)
                    : null,
                child: otherUser?.profileImage.isEmpty != false
                    ? Icon(
                        Icons.person,
                        color: AppTheme.secondaryTextColor,
                        size: 28,
                      )
                    : null,
              ),
              
              const SizedBox(width: 16),
              
              // Chat info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Username and timestamp
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            otherUser?.username ?? 'Unknown User',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.textColor,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTimestamp(chat.lastMessageTime),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Last message
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _getLastMessageText(),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.secondaryTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_hasUnreadMessages()) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppTheme.spotifyGreen,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // More options
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: AppTheme.secondaryTextColor,
                ),
                color: AppTheme.surfaceColor,
                onSelected: (value) {
                  switch (value) {
                    case 'delete':
                      onDelete?.call();
                      break;
                    case 'mute':
                      // TODO: Implement mute functionality
                      break;
                    case 'mark_read':
                      // TODO: Implement mark as read functionality
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'mark_read',
                    child: Text('Mark as Read'),
                  ),
                  const PopupMenuItem(
                    value: 'mute',
                    child: Text('Mute Notifications'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Conversation'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getLastMessageText() {
    if (lastMessage == null) {
      return 'No messages yet';
    }

    switch (lastMessage!.messageType) {
      case MessageType.text:
        return lastMessage!.content;
      case MessageType.music:
        return '🎵 Shared a song';
      case MessageType.image:
        return '📷 Shared an image';
      case MessageType.system:
        return lastMessage!.content;
      default:
        return lastMessage!.content;
    }
  }

  bool _hasUnreadMessages() {
    // TODO: Implement unread message logic
    return false;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }
}
