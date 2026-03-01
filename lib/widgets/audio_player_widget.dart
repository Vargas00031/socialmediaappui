import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/track_model.dart';
import '../services/audio_service.dart';

class AudioPlayerWidget extends StatefulWidget {
  final TrackModel track;
  final bool showFullControls;
  final VoidCallback? onClose;

  const AudioPlayerWidget({
    Key? key,
    required this.track,
    this.showFullControls = false,
    this.onClose,
  }) : super(key: key);

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioService _audioService = AudioService();
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initializeAudio();
  }

  void _initializeAudio() {
    // Listen to audio service streams
    _audioService.playingStateStream.listen((playing) {
      if (mounted) {
        setState(() => _isPlaying = playing);
      }
    });

    _audioService.currentTrackStream.listen((currentTrack) {
      if (mounted && currentTrack != null) {
        setState(() {
          _duration = _audioService.duration;
        });
      }
    });

    _audioService.positionStream.listen((position) {
      if (mounted) {
        setState(() => _position = position);
      }
    });

    _audioService.loadingStream.listen((loading) {
      if (mounted) {
        setState(() => _isLoading = loading);
      }
    });

    // Initialize audio service
    _audioService.initialize();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          if (widget.showFullControls) _buildHeader(),
          
          // Track info
          _buildTrackInfo(),
          
          // Progress bar
          _buildProgressBar(),
          
          // Controls
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            'Now Playing',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          if (widget.onClose != null)
            IconButton(
              icon: const Icon(
                Icons.close,
                color: AppTheme.secondaryTextColor,
              ),
              onPressed: widget.onClose,
            ),
        ],
      ),
    );
  }

  Widget _buildTrackInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Album cover
          Container(
            width: widget.showFullControls ? 80 : 60,
            height: widget.showFullControls ? 80 : 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppTheme.surfaceColor,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: widget.track.albumCover.isNotEmpty
                  ? Image.network(
                      widget.track.albumCover,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.album,
                        color: AppTheme.secondaryTextColor,
                        size: widget.showFullControls ? 40 : 30,
                      ),
                    )
                  : Icon(
                      Icons.album,
                      color: AppTheme.secondaryTextColor,
                      size: widget.showFullControls ? 40 : 30,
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
                  widget.track.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textColor,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.track.artist,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.showFullControls) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.track.album,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.secondaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Progress bar
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.spotifyGreen,
              inactiveTrackColor: AppTheme.surfaceColor,
              thumbColor: AppTheme.spotifyGreen,
              overlayColor: AppTheme.spotifyGreen.withOpacity(0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              trackHeight: 4,
            ),
            child: Slider(
              value: _duration.inMilliseconds > 0 
                  ? _position.inMilliseconds / _duration.inMilliseconds
                  : 0.0,
              onChanged: (value) {
                final newPosition = Duration(
                  milliseconds: (value * _duration.inMilliseconds).round(),
                );
                _audioService.seekTo(newPosition);
              },
            ),
          ),
          
          // Time labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(_position),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                ),
                Text(
                  _formatDuration(_duration),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Skip backward
          IconButton(
            icon: const Icon(
              Icons.replay_10,
              color: AppTheme.secondaryTextColor,
              size: 32,
            ),
            onPressed: () => _audioService.skipBackward(),
          ),
          
          // Previous track (placeholder)
          IconButton(
            icon: const Icon(
              Icons.skip_previous,
              color: AppTheme.secondaryTextColor,
              size: 32,
            ),
            onPressed: () {
              // TODO: Implement previous track functionality
            },
          ),
          
          // Play/Pause button
          Container(
            decoration: BoxDecoration(
              color: AppTheme.spotifyGreen,
              borderRadius: BorderRadius.circular(30),
            ),
            child: IconButton(
              icon: _isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.textColor),
                      ),
                    )
                  : Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: AppTheme.textColor,
                      size: 32,
                    ),
              onPressed: _handlePlayPause,
            ),
          ),
          
          // Next track (placeholder)
          IconButton(
            icon: const Icon(
              Icons.skip_next,
              color: AppTheme.secondaryTextColor,
              size: 32,
            ),
            onPressed: () {
              // TODO: Implement next track functionality
            },
          ),
          
          // Skip forward
          IconButton(
            icon: const Icon(
              Icons.forward_10,
              color: AppTheme.secondaryTextColor,
              size: 32,
            ),
            onPressed: () => _audioService.skipForward(),
          ),
        ],
      ),
    );
  }

  void _handlePlayPause() async {
    if (_isPlaying) {
      await _audioService.pause();
    } else {
      if (_audioService.currentTrack?.id != widget.track.id) {
        await _audioService.playTrack(widget.track);
      } else {
        await _audioService.resume();
      }
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
