import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/app_router.dart';
import '../../core/constants.dart';
import '../../viewmodels/navigation_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../main/home_view.dart';
import '../main/search_view.dart';
import '../main/messages_view.dart';
import '../main/profile_view.dart';

class NavigationView extends StatefulWidget {
  const NavigationView({Key? key}) : super(key: key);

  @override
  State<NavigationView> createState() => _NavigationViewState();
}

class _NavigationViewState extends State<NavigationView> {
  late NavigationViewModel _navigationViewModel;

  @override
  void initState() {
    super.initState();
    _navigationViewModel = NavigationViewModel();
    // Initialize auth state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthViewModel>(context, listen: false).initializeAuth();
    });
  }

  @override
  void dispose() {
    _navigationViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _navigationViewModel,
      child: Scaffold(
        backgroundColor: AppTheme.darkBackground,
        body: Consumer<NavigationViewModel>(
          builder: (context, viewModel, child) {
            return IndexedStack(
              index: viewModel.currentIndex,
              children: const [
                HomeView(),
                SearchView(),
                MessagesView(),
                ProfileView(),
              ],
            );
          },
        ),
        bottomNavigationBar: Consumer<NavigationViewModel>(
          builder: (context, viewModel, child) {
            return Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home,
                        label: 'Home',
                        index: 0,
                        viewModel: viewModel,
                      ),
                      _buildNavItem(
                        icon: Icons.search_outlined,
                        activeIcon: Icons.search,
                        label: 'Search',
                        index: 1,
                        viewModel: viewModel,
                      ),
                      _buildNavItem(
                        icon: Icons.chat_bubble_outline,
                        activeIcon: Icons.chat_bubble,
                        label: 'Messages',
                        index: 2,
                        viewModel: viewModel,
                      ),
                      _buildNavItem(
                        icon: Icons.person_outline,
                        activeIcon: Icons.person,
                        label: 'Profile',
                        index: 3,
                        viewModel: viewModel,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required NavigationViewModel viewModel,
  }) {
    final isActive = viewModel.currentIndex == index;
    
    return GestureDetector(
      onTap: () => viewModel.setIndex(index),
      child: AnimatedContainer(
        duration: AppConstants.shortAnimation,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.spotifyGreen.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: AppConstants.shortAnimation,
              child: Icon(
                isActive ? activeIcon : icon,
                key: ValueKey(isActive),
                color: isActive ? AppTheme.spotifyGreen : AppTheme.secondaryTextColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: AppConstants.shortAnimation,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isActive ? AppTheme.spotifyGreen : AppTheme.secondaryTextColor,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ) ?? TextStyle(),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
