import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/features/posts/presentation/pages/TPostCardWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full list of posts for a single user profile.
class UserPostsScreen extends StatefulWidget {
  const UserPostsScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.isOwnProfile,
  });

  final String userId;
  final String userName;
  final bool isOwnProfile;

  @override
  State<UserPostsScreen> createState() => _UserPostsScreenState();
}

class _UserPostsScreenState extends State<UserPostsScreen> {
  final PostController _postController = Get.find<PostController>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadPosts(refresh: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadPosts();
    }
  }

  Future<void> _loadPosts({bool refresh = false}) async {
    if (widget.userId.isEmpty) return;
    await _postController.fetchUserPosts(widget.userId, refresh);
  }

  Future<void> _onRefresh() => _loadPosts(refresh: true);

  @override
  Widget build(BuildContext context) {
    final title = widget.isOwnProfile ? 'My Posts' : '${widget.userName}\'s Posts';

    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        surfaceTintColor: AppColors.transparent,
        title: Text(
          title,
          style: AppTextStyles.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Obx(() {
        final posts = _postController.selfAllPosts;
        final isLoading = _postController.selfIsPaginating.value;
        final isEmpty = posts.isEmpty && !isLoading;

        if (isEmpty) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.35,
                  child: Center(
                    child: Text(
                      widget.isOwnProfile
                          ? 'You have not posted anything yet.'
                          : 'No posts to show.',
                      style: AppTextStyles.body(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _onRefresh,
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: posts.length + (isLoading || _postController.selfIsLimit.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < posts.length) {
                return TPostCardWidget(post: posts[index]);
              }

              if (isLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'You\'re all caught up!',
                    style: AppTextStyles.helper(color: AppColors.textSecondary),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
