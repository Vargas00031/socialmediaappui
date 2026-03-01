import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/track_model.dart';
import '../core/constants.dart';

class SpotifyService {
  static final SpotifyService _instance = SpotifyService._internal();
  factory SpotifyService() => _instance;
  SpotifyService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String? _accessToken;
  String? _refreshToken;
  DateTime? _tokenExpiry;

  // Authentication
  Future<bool> authenticate() async {
    try {
      final authUrl = Uri.https('accounts.spotify.com', '/authorize', {
        'response_type': 'code',
        'client_id': AppConstants.spotifyClientId,
        'scope': AppConstants.spotifyScope,
        'redirect_uri': AppConstants.spotifyRedirectUri,
        'state': _generateRandomString(16),
      });

      if (await canLaunchUrl(authUrl)) {
        await launchUrl(authUrl, mode: LaunchMode.externalApplication);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Handle Spotify callback
  Future<String?> handleCallback(String? code, String? error) async {
    if (error != null) {
      return error;
    }

    if (code == null) {
      return 'Authorization failed: No code received';
    }

    try {
      // Exchange code for access token
      final response = await http.post(
        Uri.https('accounts.spotify.com', '/api/token'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Basic ${base64.encode(
            utf8.encode('${AppConstants.spotifyClientId}:${AppConstants.spotifyClientSecret}'),
          )}',
        },
        body: {
          'grant_type': 'authorization_code',
          'code': code,
          'redirect_uri': AppConstants.spotifyRedirectUri,
        },
      );

      if (response.statusCode == 200) {
        final tokenData = json.decode(response.body);
        _accessToken = tokenData['access_token'];
        _refreshToken = tokenData['refresh_token'];
        _tokenExpiry = DateTime.now().add(Duration(seconds: tokenData['expires_in']));

        // Save tokens securely
        await _storage.write(key: 'spotify_access_token', value: _accessToken);
        await _storage.write(key: 'spotify_refresh_token', value: _refreshToken);
        await _storage.write(key: 'spotify_token_expiry', value: _tokenExpiry?.toIso8601String());

        return null;
      } else {
        return 'Failed to get access token: ${response.body}';
      }
    } catch (e) {
      return 'Authentication error: $e';
    }
  }

  // Load saved tokens
  Future<void> loadSavedTokens() async {
    try {
      _accessToken = await _storage.read(key: 'spotify_access_token');
      _refreshToken = await _storage.read(key: 'spotify_refresh_token');
      final expiryString = await _storage.read(key: 'spotify_token_expiry');
      _tokenExpiry = expiryString != null ? DateTime.parse(expiryString) : null;
    } catch (e) {
      // Handle error
    }
  }

  // Check if token is valid
  bool get isTokenValid {
    if (_accessToken == null || _tokenExpiry == null) return false;
    return DateTime.now().isBefore(_tokenExpiry!);
  }

  // Refresh access token
  Future<bool> refreshToken() async {
    try {
      if (_refreshToken == null) return false;

      final response = await http.post(
        Uri.https('accounts.spotify.com', '/api/token'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Basic ${base64.encode(
            utf8.encode('${AppConstants.spotifyClientId}:${AppConstants.spotifyClientSecret}'),
          )}',
        },
        body: {
          'grant_type': 'refresh_token',
          'refresh_token': _refreshToken!,
        },
      );

      if (response.statusCode == 200) {
        final tokenData = json.decode(response.body);
        _accessToken = tokenData['access_token'];
        if (tokenData['refresh_token'] != null) {
          _refreshToken = tokenData['refresh_token'];
        }
        _tokenExpiry = DateTime.now().add(Duration(seconds: tokenData['expires_in']));

        // Save updated tokens
        await _storage.write(key: 'spotify_access_token', value: _accessToken);
        await _storage.write(key: 'spotify_refresh_token', value: _refreshToken);
        await _storage.write(key: 'spotify_token_expiry', value: _tokenExpiry?.toIso8601String());

        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Get authenticated headers
  Future<Map<String, String>> _getHeaders() async {
    if (!isTokenValid) {
      final refreshed = await refreshToken();
      if (!refreshed) {
        throw Exception('Unable to get valid access token');
      }
    }

    return {
      'Authorization': 'Bearer $_accessToken',
      'Content-Type': 'application/json',
    };
  }

  // Search tracks
  Future<SearchResult> searchTracks(String query, {int limit = 20, int offset = 0}) async {
    try {
      if (query.trim().isEmpty) {
        return SearchResult.success([]);
      }

      final headers = await _getHeaders();
      final response = await http.get(
        Uri.https('api.spotify.com', '/v1/search', {
          'q': query,
          'type': 'track',
          'limit': limit.toString(),
          'offset': offset.toString(),
        }),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final tracks = (data['tracks']['items'] as List)
            .map((track) => TrackModel.fromSpotify(track))
            .toList();

        return SearchResult.success(tracks);
      } else if (response.statusCode == 401) {
        // Token expired, try to refresh and retry
        if (await refreshToken()) {
          return searchTracks(query, limit: limit, offset: offset);
        }
        return SearchResult.error('Authentication failed');
      } else {
        return SearchResult.error('Search failed: ${response.statusCode}');
      }
    } catch (e) {
      return SearchResult.error('Search error: $e');
    }
  }

  // Get track details
  Future<TrackResult> getTrack(String trackId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.https('api.spotify.com', '/v1/tracks/$trackId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final track = TrackModel.fromSpotify(json.decode(response.body));
        return TrackResult.success(track);
      } else if (response.statusCode == 401) {
        if (await refreshToken()) {
          return getTrack(trackId);
        }
        return TrackResult.error('Authentication failed');
      } else {
        return TrackResult.error('Failed to get track: ${response.statusCode}');
      }
    } catch (e) {
      return TrackResult.error('Track error: $e');
    }
  }

  // Get user's Spotify profile
  Future<UserProfileResult> getUserProfile() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.https('api.spotify.com', '/v1/me'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final profile = SpotifyUserProfile(
          id: data['id'] ?? '',
          displayName: data['display_name'] ?? '',
          email: data['email'] ?? '',
          imageUrl: data['images']?.isNotEmpty == true 
              ? data['images'][0]['url'] 
              : null,
          country: data['country'] ?? '',
          product: data['product'] ?? '',
        );
        return UserProfileResult.success(profile);
      } else if (response.statusCode == 401) {
        if (await refreshToken()) {
          return getUserProfile();
        }
        return UserProfileResult.error('Authentication failed');
      } else {
        return UserProfileResult.error('Failed to get profile: ${response.statusCode}');
      }
    } catch (e) {
      return UserProfileResult.error('Profile error: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      // Revoke token (optional)
      if (_accessToken != null) {
        await http.post(
          Uri.https('accounts.spotify.com', '/api/token/revoke'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'Authorization': 'Basic ${base64.encode(
              utf8.encode('${AppConstants.spotifyClientId}:${AppConstants.spotifyClientSecret}'),
            )}',
          },
          body: {
            'token': _accessToken!,
            'token_type_hint': 'access_token',
          },
        );
      }
    } catch (e) {
      // Ignore revoke errors
    } finally {
      // Clear local tokens
      await _storage.delete(key: 'spotify_access_token');
      await _storage.delete(key: 'spotify_refresh_token');
      await _storage.delete(key: 'spotify_token_expiry');
      _accessToken = null;
      _refreshToken = null;
      _tokenExpiry = null;
    }
  }

  // Helper methods
  String _generateRandomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return String.fromCharCodes(Iterable.generate(
      length,
      (index) => chars.codeUnitAt((random + index) % chars.length),
    ));
  }
}

// Result classes
class SearchResult {
  final bool success;
  final List<TrackModel> tracks;
  final String? error;

  SearchResult.success(this.tracks) : success = true, error = null;
  SearchResult.error(this.error) : success = false, tracks = [];
}

class TrackResult {
  final bool success;
  final TrackModel? track;
  final String? error;

  TrackResult.success(this.track) : success = true, error = null;
  TrackResult.error(this.error) : success = false, track = null;
}

class UserProfileResult {
  final bool success;
  final SpotifyUserProfile? profile;
  final String? error;

  UserProfileResult.success(this.profile) : success = true, error = null;
  UserProfileResult.error(this.error) : success = false, profile = null;
}

class SpotifyUserProfile {
  final String id;
  final String displayName;
  final String email;
  final String? imageUrl;
  final String country;
  final String product;

  SpotifyUserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    this.imageUrl,
    required this.country,
    required this.product,
  });
}
