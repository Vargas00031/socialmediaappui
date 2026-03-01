import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/track_model.dart';

class TrackCard extends StatelessWidget {
  final TrackModel track;
  final VoidCallback? onTap;
  final VoidCallback? onShare;
  final VoidCallback? onPlay;
  final bool showActions;

  const TrackCard({
    Key? key,
    required this.track,
    this.onTap,
    this.onShare,
    this.onPlay,
    this.showActions = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Album cover
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppTheme.surfaceColor,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: track.albumCover.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: track.albumCover,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppTheme.surfaceColor,
                            child: Icon(
                              Icons.album,
                              color: AppTheme.secondaryTextColor,
                              size: 24,
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppTheme.surfaceColor,
                            child: Icon(
                              Icons.album,
                              color: AppTheme.secondaryTextColor,
                              size: 24,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.album,
                          color: AppTheme.secondaryTextColor,
                          size: 24,
                        ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Track info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      track.artist,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.secondaryTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          track.album,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.secondaryTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.secondaryTextColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          track.durationFormatted,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              if (showActions) ...[
                const SizedBox(width: 12),
                
                // Actions
                Column(
                  children: [
                    // Play button
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.spotifyGreen,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.play_arrow,
                          color: AppTheme.textColor,
                          size: 20,
                        ),
                        onPressed: onPlay,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Share button
                    IconButton(
                      icon: Icon(
                        Icons.share_outlined,
                        color: AppTheme.secondaryTextColor,
                        size: 20,
                      ),
                      onPressed: onShare,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
