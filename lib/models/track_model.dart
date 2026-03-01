class TrackModel {
  final String id;
  final String name;
  final String artist;
  final String album;
  final String albumCover;
  final String previewUrl;
  final String? fullTrackUrl;
  final int durationMs;
  final String spotifyUrl;
  final List<String> artists;
  final DateTime? releaseDate;
  final int popularity;
  final bool isExplicit;

  TrackModel({
    required this.id,
    required this.name,
    required this.artist,
    required this.album,
    required this.albumCover,
    required this.previewUrl,
    this.fullTrackUrl,
    required this.durationMs,
    required this.spotifyUrl,
    this.artists = const [],
    this.releaseDate,
    this.popularity = 0,
    this.isExplicit = false,
  });

  factory TrackModel.fromSpotify(Map<String, dynamic> spotifyTrack) {
    final album = spotifyTrack['album'] ?? {};
    final artists = spotifyTrack['artists'] as List? ?? [];
    
    return TrackModel(
      id: spotifyTrack['id'] ?? '',
      name: spotifyTrack['name'] ?? '',
      artist: artists.isNotEmpty ? artists[0]['name'] ?? '' : '',
      album: album['name'] ?? '',
      albumCover: album['images']?.isNotEmpty == true 
          ? album['images'][0]['url'] ?? ''
          : '',
      previewUrl: spotifyTrack['preview_url'] ?? '',
      durationMs: spotifyTrack['duration_ms'] ?? 0,
      spotifyUrl: spotifyTrack['external_urls']?['spotify'] ?? '',
      artists: artists.map((a) => a['name'] as String).toList(),
      releaseDate: album['release_date'] != null 
          ? DateTime.tryParse(album['release_date'])
          : null,
      popularity: spotifyTrack['popularity'] ?? 0,
      isExplicit: spotifyTrack['explicit'] ?? false,
    );
  }

  factory TrackModel.fromMap(Map<String, dynamic> map) {
    return TrackModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      artist: map['artist'] ?? '',
      album: map['album'] ?? '',
      albumCover: map['albumCover'] ?? '',
      previewUrl: map['previewUrl'] ?? '',
      fullTrackUrl: map['fullTrackUrl'],
      durationMs: map['durationMs'] ?? 0,
      spotifyUrl: map['spotifyUrl'] ?? '',
      artists: List<String>.from(map['artists'] ?? []),
      releaseDate: map['releaseDate']?.toDate(),
      popularity: map['popularity'] ?? 0,
      isExplicit: map['isExplicit'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'artist': artist,
      'album': album,
      'albumCover': albumCover,
      'previewUrl': previewUrl,
      'fullTrackUrl': fullTrackUrl,
      'durationMs': durationMs,
      'spotifyUrl': spotifyUrl,
      'artists': artists,
      'releaseDate': releaseDate,
      'popularity': popularity,
      'isExplicit': isExplicit,
    };
  }

  TrackModel copyWith({
    String? id,
    String? name,
    String? artist,
    String? album,
    String? albumCover,
    String? previewUrl,
    String? fullTrackUrl,
    int? durationMs,
    String? spotifyUrl,
    List<String>? artists,
    DateTime? releaseDate,
    int? popularity,
    bool? isExplicit,
  }) {
    return TrackModel(
      id: id ?? this.id,
      name: name ?? this.name,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumCover: albumCover ?? this.albumCover,
      previewUrl: previewUrl ?? this.previewUrl,
      fullTrackUrl: fullTrackUrl ?? this.fullTrackUrl,
      durationMs: durationMs ?? this.durationMs,
      spotifyUrl: spotifyUrl ?? this.spotifyUrl,
      artists: artists ?? this.artists,
      releaseDate: releaseDate ?? this.releaseDate,
      popularity: popularity ?? this.popularity,
      isExplicit: isExplicit ?? this.isExplicit,
    );
  }

  String get durationFormatted {
    final duration = Duration(milliseconds: durationMs);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get artistsFormatted {
    if (artists.isEmpty) return artist;
    if (artists.length <= 2) return artists.join(' & ');
    return '${artists.take(2).join(' & ')} & ${artists.length - 2} more';
  }

  bool get hasPreview => previewUrl.isNotEmpty;
  bool get hasFullTrack => fullTrackUrl?.isNotEmpty == true;
}
