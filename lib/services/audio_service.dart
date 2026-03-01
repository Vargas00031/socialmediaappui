import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import '../models/track_model.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();
  TrackModel? _currentTrack;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  // Stream controllers
  final StreamController<bool> _playingStateController = StreamController<bool>.broadcast();
  final StreamController<TrackModel?> _currentTrackController = StreamController<TrackModel?>.broadcast();
  final StreamController<Duration> _positionController = StreamController<Duration>.broadcast();
  final StreamController<Duration> _durationController = StreamController<Duration>.broadcast();
  final StreamController<bool> _loadingController = StreamController<bool>.broadcast();

  // Getters
  bool get isPlaying => _isPlaying;
  TrackModel? get currentTrack => _currentTrack;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isLoading => _isLoading;

  // Streams
  Stream<bool> get playingStateStream => _playingStateController.stream;
  Stream<TrackModel?> get currentTrackStream => _currentTrackController.stream;
  Stream<Duration> get positionStream => _positionController.stream;
  Stream<Duration> get durationStream => _durationController.stream;
  Stream<bool> get loadingStream => _loadingController.stream;

  Future<void> initialize() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      
      // Listen to player state changes
      _player.playerStateStream.listen((state) {
        _isPlaying = state.playing;
        _playingStateController.add(_isPlaying);
      });

      // Listen to position changes
      _player.positionStream.listen((position) {
        _position = position;
        _positionController.add(position);
      });

      // Listen to duration changes
      _player.durationStream.listen((duration) {
        if (duration != null) {
          _duration = duration;
          _durationController.add(duration);
        }
      });

      // Listen to player events
      _player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          _onTrackCompleted();
        }
      });
    } catch (e) {
      // Handle initialization error
    }
  }

  Future<void> playTrack(TrackModel track) async {
    try {
      _setLoading(true);

      // Use preview URL if available, otherwise try full track URL
      final audioUrl = track.hasPreview ? track.previewUrl : track.fullTrackUrl;
      
      if (audioUrl.isEmpty) {
        throw Exception('No audio URL available for this track');
      }

      await _player.setUrl(audioUrl);
      await _player.play();
      
      _currentTrack = track;
      _currentTrackController.add(track);
    } catch (e) {
      // Handle playback error
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      // Handle pause error
    }
  }

  Future<void> resume() async {
    try {
      await _player.play();
    } catch (e) {
      // Handle resume error
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
      _currentTrack = null;
      _currentTrackController.add(null);
      _position = Duration.zero;
      _duration = Duration.zero;
    } catch (e) {
      // Handle stop error
    }
  }

  Future<void> seekTo(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      // Handle seek error
    }
  }

  Future<void> skipForward({Duration duration = const Duration(seconds: 10)}) async {
    try {
      final newPosition = _position + duration;
      if (newPosition < _duration) {
        await seekTo(newPosition);
      }
    } catch (e) {
      // Handle skip error
    }
  }

  Future<void> skipBackward({Duration duration = const Duration(seconds: 10)}) async {
    try {
      final newPosition = _position - duration;
      if (newPosition > Duration.zero) {
        await seekTo(newPosition);
      } else {
        await seekTo(Duration.zero);
      }
    } catch (e) {
      // Handle skip error
    }
  }

  void _onTrackCompleted() {
    // Handle track completion
    // Could auto-play next track or stop playback
    stop();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    _loadingController.add(loading);
  }

  // Dispose resources
  void dispose() {
    _player.dispose();
    _playingStateController.close();
    _currentTrackController.close();
    _positionController.close();
    _durationController.close();
    _loadingController.close();
  }
}
