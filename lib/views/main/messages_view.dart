import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../viewmodels/messages_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/chat_list_item.dart';
import '../../widgets/loading_widget.dart';

class MessagesView extends StatefulWidget {
  const MessagesView({Key? key}) : super(key: key);

  @override
  State<MessagesView> createState() => _MessagesViewState();
}

class _MessagesViewState extends State<MessagesView> {
  late MessagesViewModel _messagesViewModel;

  @override
  void initState() {
    super.initState();
    _messagesViewModel = MessagesViewModel();
    _initializeData();
  }

  void _initializeData() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _messagesViewModel.loadUserChats(authViewModel.currentUser!.uid);
    }
  }

  @override
  void dispose() {
    _messagesViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _messagesViewModel,
      child: Scaffold(
        backgroundColor: AppTheme.darkBackground,
        appBar: _buildAppBar(),
        body: Consumer<MessagesViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading && viewModel.chats.isEmpty) {
              return const LoadingWidget(message: 'Loading conversations...');
            }

            if (viewModel.error != null && viewModel.chats.isEmpty) {
              return _buildErrorState(viewModel.error!);
            }

            if (viewModel.chats.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: _refreshChats,
              color: AppTheme.spotifyGreen,
              child: ListView.builder(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                itemCount: viewModel.chats.length,
                itemBuilder: (context, index) {
                  final chat = viewModel.chats[index];
                  return ChatListItem(
                    chat: chat,
                    onTap: () => _handleChatTap(chat),
                    onDelete: () => _handleDeleteChat(chat.chatId),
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
      title: Text(
        'Messages',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: AppTheme.textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.search,
            color: AppTheme.textColor,
          ),
          onPressed: _handleSearch,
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
            ElevatedButton(
              onPressed: _refreshChats,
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: AppTheme.secondaryTextColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No conversations yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start sharing music with your friends!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _handleNewMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.spotifyGreen,
              ),
              child: const Text('Start a Conversation'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _handleNewMessage,
      backgroundColor: AppTheme.spotifyGreen,
      child: const Icon(
        Icons.message,
        color: AppTheme.textColor,
      ),
    );
  }

  Future<void> _refreshChats() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    if (authViewModel.currentUser != null) {
      await _messagesViewModel.loadUserChats(authViewModel.currentUser!.uid);
    }
  }

  void _handleChatTap(chat) {
    // TODO: Navigate to chat screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chat feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleDeleteChat(String chatId) {
    // TODO: Implement delete chat functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Delete chat feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleSearch() {
    // TODO: Implement search functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Search messages feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }

  void _handleNewMessage() {
    // TODO: Navigate to new message screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('New message feature coming soon!'),
        backgroundColor: AppTheme.warningColor,
      ),
    );
  }
}
