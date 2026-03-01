import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../viewmodels/search_viewmodel.dart';
import '../../widgets/track_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_text_field.dart';

class SearchView extends StatefulWidget {
  const SearchView({Key? key}) : super(key: key);

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late SearchViewModel _searchViewModel;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchViewModel = SearchViewModel();
    _searchController.addListener(_onSearchChanged);
    
    // Request focus on the search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      _searchViewModel.searchTracks(query);
    } else {
      _searchViewModel.clearResults();
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _searchViewModel,
      child: Scaffold(
        backgroundColor: AppTheme.darkBackground,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            // Search field
            _buildSearchField(),
            
            // Content
            Expanded(
              child: Consumer<SearchViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.isLoading && viewModel.searchResults.isEmpty) {
                    return const LoadingWidget(message: 'Searching for music...');
                  }

                  if (viewModel.error != null) {
                    return _buildErrorState(viewModel.error!);
                  }

                  if (viewModel.searchResults.isEmpty && _searchController.text.isNotEmpty) {
                    return _buildNoResultsState();
                  }

                  if (viewModel.searchResults.isEmpty) {
                    return _buildInitialSearchState();
                  }

                  return _buildSearchResults();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.darkBackground,
      elevation: 0,
      title: Text(
        'Search Music',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: AppTheme.textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: CustomTextField(
        controller: _searchController,
        label: '',
        hint: 'Search for songs, artists, or albums...',
        prefixIcon: Icons.search,
        focusNode: _searchFocusNode,
        textInputAction: TextInputAction.search,
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) {
            _searchViewModel.searchTracks(value.trim());
          }
        },
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Search Error',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _searchViewModel.searchTracks(_searchController.text.trim()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.spotifyGreen,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_off,
              size: 64,
              color: AppTheme.secondaryTextColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching with different keywords',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialSearchState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: AppTheme.secondaryTextColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Search for Music',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Find songs to share with your friends',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 32),
            _buildSearchSuggestions(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSuggestions() {
    final suggestions = [
      'Pop',
      'Rock',
      'Hip Hop',
      'Electronic',
      'Jazz',
      'Classical',
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: suggestions.map((genre) {
        return ActionChip(
          label: Text(genre),
          backgroundColor: AppTheme.surfaceColor,
          labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textColor,
          ),
          onPressed: () {
            _searchController.text = genre;
            _searchViewModel.searchTracks(genre);
          },
        );
      }).toList(),
    );
  }

  Widget _buildSearchResults() {
    return Consumer<SearchViewModel>(
      builder: (context, viewModel, child) {
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
          itemCount: viewModel.searchResults.length,
          itemBuilder: (context, index) {
            final track = viewModel.searchResults[index];
            return TrackCard(
              track: track,
              onTap: () => _handleTrackTap(track),
              onShare: () => _handleTrackShare(track),
              onPlay: () => _handleTrackPlay(track),
            );
          },
        );
      },
    );
  }

  void _handleTrackTap(track) {
    // TODO: Navigate to track details
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Track details coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleTrackShare(track) {
    // TODO: Implement track sharing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Track sharing coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleTrackPlay(track) {
    // TODO: Implement track playback
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Track playback coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }
}
