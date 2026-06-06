/// Feed card for one [PostModel]: header, media, engagement totals, and the
/// react / comment / share bar. The main column opens post details via GetX when
/// [enableNavigation] is true and the post id is valid; reactions and comment
/// counts are driven by [PostCardProvider] plus [PostController] API calls.
library;

import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/features/posts/presentation/providers/post_card_provider.dart';
import 'package:alconnect/features/posts/presentation/widgets/post_card_sections.dart';
import 'package:alconnect/features/posts/presentation/widgets/post_comment_sheet.dart';
import 'package:alconnect/features/posts/presentation/widgets/post_reaction_picker.dart';
import 'package:alconnect/models/post/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class TPostCardWidget extends StatelessWidget {
  const TPostCardWidget({
    super.key,
    required this.post,
    this.enableNavigation = true,
  });

  final PostModel post;
  final bool enableNavigation;

  PostController get _postController => Get.find<PostController>();

  // Null when NavigationController is not registered yet (e.g. early app init).
  NavigationController? get _navigationController =>
      Get.isRegistered<NavigationController>()
          ? Get.find<NavigationController>()
          : null;

  // Transparent full-screen dialog; picker is positioned in screen coordinates
  // next to the react button (see layout math below).
  Future<void> _handleReactionTap(
    BuildContext context,
    PostCardProvider provider,
    GlobalKey reactButtonKey,
  ) async {
    final buttonContext = reactButtonKey.currentContext;
    if (buttonContext == null) return;

    final renderBox = buttonContext.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final buttonOffset = renderBox.localToGlobal(Offset.zero);
    final buttonSize = renderBox.size;
    const iconSize = 42.0;
    const iconGap = 8.0;
    const rowWidth = (iconSize * 3) + (iconGap * 2);
    const rowHeight = 48.0;
    const verticalGap = 10.0;

    final media = MediaQuery.of(context);
    final safeTop = media.padding.top + 8;
    final safeBottom = media.size.height - media.padding.bottom - 8;

    // Prefer above the button; if that clips the status bar, flip below and
    // clamp to the bottom safe inset.
    var top = buttonOffset.dy - rowHeight - verticalGap;
    if (top < safeTop) {
      top = buttonOffset.dy + buttonSize.height + verticalGap;
      if (top + rowHeight > safeBottom) {
        top = safeBottom - rowHeight;
      }
    }

    var left = buttonOffset.dx;
    final maxLeft = media.size.width - rowWidth - 8;
    if (left > maxLeft) left = maxLeft;
    if (left < 8) left = 8; // keep picker on-screen horizontally

    final selectedReaction = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'reactions',
      barrierColor: AppColors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (_, __, ___) {
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned(
                left: left,
                top: top,
                child: PostReactionPicker(
                  selectedReaction: provider.selectedReaction,
                  likeCount: provider.post.likes,
                  clapCount: provider.post.claps,
                  loveCount: provider.post.loves,
                  iconGap: iconGap,
                  onReactionSelected: (reactionType) {
                    Navigator.of(context).pop(reactionType);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selectedReaction == null) return; // user dismissed without choosing

    final isSuccess = await provider.reactToPost(
      reactionType: selectedReaction,
      controller: _postController,
    );

    if (!isSuccess && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update reaction. Try again.')),
      );
    }
  }

  // Comment thread sheet: loads via PostController, identity from nav when ready.
  Future<void> _handleCommentTap(
    BuildContext parentContext,
    PostCardProvider provider,
  ) async {
    await showModalBottomSheet<void>(
      context: parentContext,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final currentUserId =
            (_navigationController?.currentUser.value?.id ?? '').trim();
        // Post author may delete any comment on their own post.
        final isPostOwner = currentUserId.isNotEmpty &&
            currentUserId == provider.post.userId.trim();

        return PostCommentSheet(
          currentUserId: currentUserId,
          currentUserName: (_navigationController?.currentUser.value?.name ?? '').trim().isEmpty 
              ? (_navigationController?.currentUser.value?.email ?? '').split('@').first
              : _navigationController?.currentUser.value?.name,
          currentUserPhotoUrl: _navigationController?.currentUser.value?.photoURL,
          currentUserHeadline: _navigationController?.currentUser.value?.headline,
          canDeleteAnyComment: isPostOwner,
          loadComments: () {
            if (provider.post.id <= 0) {
              // Placeholder / invalid cards: avoid hitting the API.
              return Future.value(const <Map<String, dynamic>>[]);
            }
            return _postController.fetchCommentsForPost(postId: provider.post.id);
          },
          onSubmit: (comment) async {
            if (provider.post.id <= 0) {
              ScaffoldMessenger.of(parentContext).showSnackBar(
                const SnackBar(content: Text('Invalid post id')),
              );
              return false;
            }

            final newCommentCount = await _postController.addCommentToPost(
              postId: provider.post.id,
              comment: comment,
              currentCommentCount: provider.post.totalComments,
            );

            if (newCommentCount == null) {
              if (!parentContext.mounted) return false;
              ScaffoldMessenger.of(parentContext).showSnackBar(
                const SnackBar(
                  content: Text('Could not add comment. Try again.'),
                ),
              );
              return false;
            }

            provider.updateCommentCount(newCommentCount);

            ScaffoldMessenger.of(parentContext).showSnackBar(
              const SnackBar(content: Text('Comment added')),
            );
            return true;
          },
          onUpdateComment: (commentId, updatedComment) async {
            if (commentId.trim().isEmpty) return false;

            final isSuccess = await _postController.updateCommentOnPost(
              commentId: commentId,
              comment: updatedComment,
            );

            if (!isSuccess && parentContext.mounted) {
              ScaffoldMessenger.of(parentContext).showSnackBar(
                const SnackBar(
                  content: Text('Could not update comment. Try again.'),
                ),
              );
            }
            return isSuccess;
          },
          onDeleteComment: (commentId) async {
            if (commentId.trim().isEmpty) return false;

            final isSuccess = await _postController.deleteCommentFromPost(
              commentId: commentId,
            );

            if (isSuccess) {
              provider.decrementCommentCount();
            }

            if (!isSuccess && parentContext.mounted) {
              ScaffoldMessenger.of(parentContext).showSnackBar(
                const SnackBar(
                  content: Text('Could not delete comment. Try again.'),
                ),
              );
            }
            return isSuccess;
          },
        );
      },
    );
  }

  // No platform share sheet yet — copy text (+ first image URL) to clipboard.
  Future<void> _handleShareTap(BuildContext context, PostModel post) async {
    final shareText = StringBuffer()
      ..writeln(post.username.isNotEmpty ? post.username : 'Unknown User')
      ..writeln(post.headline)
      ..writeln(post.description);

    if (post.postImages.isNotEmpty) {
      shareText.writeln(post.postImages.first);
    }

    await Clipboard.setData(ClipboardData(text: shareText.toString().trim()));

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post copied to clipboard')),
    );
  }

  void _openPostDetails() {
    // Parent may disable navigation (e.g. preview); invalid ids skip GetX route.
    if (!enableNavigation || post.id <= 0) return;
    Get.toNamed(
      AppRoutes.postDetails,
      arguments: {
        'post': post,
        'postId': post.id,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Fresh provider per widget instance — holds optimistic reaction + counts.
    return ChangeNotifierProvider(
      create: (_) => PostCardProvider(post: post),
      child: Builder(
        builder: (context) {
          // Measuring anchor for positioning PostReactionPicker near the button.
          final reactButtonKey = GlobalKey();

          return Consumer<PostCardProvider>(
            builder: (context, provider, _) {
              final currentPost = provider.post;
              final totalReactions =
                  currentPost.likes + currentPost.loves + currentPost.claps;
              final createdAt = currentPost.createdAt?.toLocal();
              // Time-only label; full date logic lives in detail screen if needed.
              final createdTime = createdAt == null
                  ? 'Recently'
                  : '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 0,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.border),
                ),
                color: AppColors.surface,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: _openPostDetails,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PostCardHeaderSection(
                            post: currentPost,
                            createdTime: createdTime,
                          ),
                          PostCardMediaSection(postImages: currentPost.postImages),
                          const SizedBox(height: 10),
                          PostCardStatsSection(
                            totalReactions: totalReactions,
                            totalComments: currentPost.totalComments,
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: AppColors.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: PostCardActionsSection(
                        reactButtonKey: reactButtonKey,
                        currentUserReaction: provider.selectedReaction,
                        onReactTap: () => _handleReactionTap(
                          context,
                          provider,
                          reactButtonKey,
                        ),
                        onCommentTap: () => _handleCommentTap(context, provider),
                        onShareTap: () => _handleShareTap(context, currentPost),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}