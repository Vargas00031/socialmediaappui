import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../widgets/post_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_button.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late HomeViewModel _homeViewModel;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _homeViewModel = HomeViewModel();
    _initializeData();
    _setupScrollListener();
  }

  void _initializeData() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _homeViewModel.loadFeedPosts(authViewModel.currentUser!.uid);
    }
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= 
          _scrollController.position.maxScrollExtent - 200) {
        _loadMorePosts();
      }
    });
  }

  void _loadMorePosts() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _homeViewModel.loadMorePosts(authViewModel.currentUser!.uid);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _homeViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _homeViewModel,
      child: Scaffold(
        backgroundColor: AppTheme.darkBackground,
        appBar: _buildAppBar(),
        body: Consumer<HomeViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading && viewModel.posts.isEmpty) {
              return const LoadingWidget(message: 'Loading your feed...');
            }

            if (viewModel.error != null && viewModel.posts.isEmpty) {
              return _buildErrorState(viewModel.error!);
            }

            if (viewModel.posts.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: _refreshFeed,
              color: AppTheme.spotifyGreen,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                itemCount: viewModel.posts.length + (viewModel.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == viewModel.posts.length && viewModel.hasMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.spotifyGreen,
                        ),
                      ),
                    );
                  }

                  final post = viewModel.posts[index];
                  return PostCard(
                    post: post,
                    onLike: () => _handleLike(post.postId),
                    onComment: () => _handleComment(post),
                    onShare: () => _handleShare(post),
                    onProfileTap: () => _handleProfileTap(post.userId),
                  );
                },
              ),
            );
          },
        ),
        floatingActionButton: _buildFloatingActionButton(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.darkBackground,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.spotifyGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.music_note,
              color: AppTheme.textColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppTheme.textColor,
          ),
          onPressed: _handleNotifications,
        ),
      ],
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
              'Oops! Something went wrong',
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
            CustomButton(
              text: 'Try Again',
              onPressed: _refreshFeed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_video,
              size: 64,
              color: AppTheme.secondaryTextColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No music posts yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to share a song with the community!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Share Your First Song',
              onPressed: _handleShareMusic,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _handleShareMusic,
      backgroundColor: AppTheme.spotifyGreen,
      child: const Icon(
        Icons.add,
        color: AppTheme.textColor,
      ),
    );
  }

  Future<void> _refreshFeed() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _homeViewModel.refreshFeed(authViewModel.currentUser!.uid);
    }
  }

  void _handleLike(String postId) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _homeViewModel.likePost(postId, authViewModel.currentUser!.uid);
    }
  }

  void _handleComment(post) {
    // TODO: Navigate to comments screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Comments feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleShare(post) {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleProfileTap(String userId) {
    // TODO: Navigate to user profile
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User profile feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleNotifications() {
    // TODO: Navigate to notifications
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifications feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleShareMusic() {
    // TODO: Navigate to music sharing screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Music sharing feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }
}
