import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/user_stats_widget.dart';
import '../../widgets/post_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_button.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late ProfileViewModel _profileViewModel;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _profileViewModel = ProfileViewModel();
    _initializeData();
  }

  void _initializeData() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _profileViewModel.loadUserProfile(authViewModel.currentUser!.uid);
      await _profileViewModel.loadUserPosts(authViewModel.currentUser!.uid);
    }
  }

  @override
  void dispose() {
    _profileViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _profileViewModel,
      child: Scaffold(
        backgroundColor: AppTheme.darkBackground,
        appBar: _buildAppBar(),
        body: Consumer<ProfileViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading && viewModel.user == null) {
              return const LoadingWidget(message: 'Loading profile...');
            }

            if (viewModel.error != null && viewModel.user == null) {
              return _buildErrorState(viewModel.error!);
            }

            if (viewModel.user == null) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: _refreshProfile,
              color: AppTheme.spotifyGreen,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile header
                    _buildProfileHeader(viewModel.user!),
                    
                    const SizedBox(height: 24),
                    
                    // User stats
                    UserStatsWidget(
                      followersCount: viewModel.user!.followersCount,
                      followingCount: viewModel.user!.followingCount,
                      postsCount: viewModel.posts.length,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Bio
                    if (viewModel.user!.bio.isNotEmpty) ...[
                      Text(
                        'Bio',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        viewModel.user!.bio,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    
                    // Posts section
                    Text(
                      'Shared Music',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Posts list
                    if (viewModel.isLoading && viewModel.posts.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(
                            color: AppTheme.spotifyGreen,
                          ),
                        ),
                      )
                    else if (viewModel.posts.isEmpty)
                      _buildEmptyPostsState()
                    else
                      _buildPostsList(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.darkBackground,
      elevation: 0,
      title: Text(
        'Profile',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: AppTheme.textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.settings_outlined,
            color: AppTheme.textColor,
          ),
          onPressed: _handleSettings,
        ),
      ],
    );
  }

  Widget _buildProfileHeader(user) {
    return Row(
      children: [
        // Profile picture
        GestureDetector(
          onTap: _handleProfilePictureTap,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: AppTheme.surfaceColor,
                backgroundImage: user.profileImage.isNotEmpty &&
                        user.profileImage != AppConstants.defaultProfileImage
                    ? NetworkImage(user.profileImage)
                    : null,
                child: user.profileImage.isEmpty ||
                        user.profileImage == AppConstants.defaultProfileImage
                    ? Icon(
                        Icons.person,
                        color: AppTheme.secondaryTextColor,
                        size: 50,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppTheme.spotifyGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: AppTheme.textColor,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(width: 20),
        
        // User info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.username,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    user.isOnline ? Icons.circle : Icons.circle_outlined,
                    color: user.isOnline ? AppTheme.successColor : AppTheme.secondaryTextColor,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    user.isOnline ? 'Online' : 'Offline',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: user.isOnline ? AppTheme.successColor : AppTheme.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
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
              'Profile Error',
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
              onPressed: _refreshProfile,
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
              Icons.person_outline,
              size: 64,
              color: AppTheme.secondaryTextColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Profile Not Found',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to load your profile information',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyPostsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.music_video,
              size: 64,
              color: AppTheme.secondaryTextColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No shared music yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start sharing your favorite songs!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsList() {
    return Consumer<ProfileViewModel>(
      builder: (context, viewModel, child) {
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: viewModel.posts.length,
          itemBuilder: (context, index) {
            final post = viewModel.posts[index];
            return PostCard(
              post: post,
              user: viewModel.user,
              onLike: () => _handleLike(post.postId),
              onComment: () => _handleComment(post),
              onShare: () => _handleShare(post),
            );
          },
        );
      },
    );
  }

  Future<void> _refreshProfile() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _profileViewModel.loadUserProfile(authViewModel.currentUser!.uid);
      await _profileViewModel.loadUserPosts(authViewModel.currentUser!.uid);
    }
  }

  void _handleProfilePictureTap() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildProfilePictureOptions(),
    );
  }

  Widget _buildProfilePictureOptions() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Update Profile Picture',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: Icon(
              Icons.camera_alt,
              color: AppTheme.spotifyGreen,
            ),
            title: Text(
              'Take Photo',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: Icon(
              Icons.photo_library,
              color: AppTheme.spotifyGreen,
            ),
            title: Text(
              'Choose from Gallery',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(source: source);
      if (image != null) {
        // TODO: Upload image and update profile
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image upload coming soon!'),
            backgroundColor: AppTheme.warningColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _handleLike(String postId) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _profileViewModel.likePost(postId, authViewModel.currentUser!.uid);
    }
  }

  void _handleComment(post) {
    // TODO: Navigate to comments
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

  void _handleSettings() {
    // TODO: Navigate to settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }
}
