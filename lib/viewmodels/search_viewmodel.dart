import 'package:flutter/material.dart';
import '../models/track_model.dart';
import '../services/spotify_service.dart';

class SearchViewModel extends ChangeNotifier {
  final SpotifyService _spotifyService = SpotifyService();
  
  List<TrackModel> _searchResults = [];
  bool _isLoading = false;
  String? _error;
  String _currentQuery = '';

  // Getters
  List<TrackModel> get searchResults => List.unmodifiable(_searchResults);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentQuery => _currentQuery;

  // Search tracks
  Future<void> searchTracks(String query) async {
    if (query.trim().isEmpty) {
      clearResults();
      return;
    }

    if (_currentQuery == query && _searchResults.isNotEmpty) {
      return; // Already searched for this query
    }

    _setLoading(true);
    _clearError();
    _currentQuery = query;

    try {
      final result = await _spotifyService.searchTracks(query, limit: 50);
      
      if (result.success) {
        _searchResults = result.tracks;
        notifyListeners();
      } else {
        _setError(result.error ?? 'Search failed');
      }
    } catch (e) {
      _setError('Search error: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load more results (pagination)
  Future<void> loadMoreResults() async {
    if (_isLoading || _currentQuery.isEmpty || _searchResults.isEmpty) return;

    _setLoading(true);

    try {
      final result = await _spotifyService.searchTracks(
        _currentQuery,
        limit: 50,
        offset: _searchResults.length,
      );
      
      if (result.success) {
        _searchResults.addAll(result.tracks);
        notifyListeners();
      } else {
        _setError(result.error ?? 'Failed to load more results');
      }
    } catch (e) {
      _setError('Failed to load more results: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Clear search results
  void clearResults() {
    _searchResults.clear();
    _currentQuery = '';
    _clearError();
    notifyListeners();
  }

  // Refresh search
  Future<void> refreshSearch() async {
    if (_currentQuery.isNotEmpty) {
      await searchTracks(_currentQuery);
    }
  }

  // Get track by ID
  Future<TrackModel?> getTrackDetails(String trackId) async {
    try {
      final result = await _spotifyService.getTrack(trackId);
      
      if (result.success && result.track != null) {
        return result.track!;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
