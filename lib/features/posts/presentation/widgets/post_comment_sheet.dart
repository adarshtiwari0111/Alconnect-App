import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/post_comment_sheet_provider.dart';

class PostCommentSheet extends StatelessWidget {
  const PostCommentSheet({
    super.key,
    required this.onSubmit,
    required this.loadComments,
    required this.onUpdateComment,
    required this.onDeleteComment,
    this.canDeleteAnyComment = false,
    this.currentUserId,
    this.currentUserName,
    this.currentUserPhotoUrl,
    this.currentUserHeadline,
  });

  final Future<bool> Function(String comment) onSubmit;
  final Future<List<Map<String, dynamic>>> Function() loadComments;
  final Future<bool> Function(String commentId, String updatedComment)
      onUpdateComment;
  final Future<bool> Function(String commentId) onDeleteComment;
  final bool canDeleteAnyComment;
  final String? currentUserId;
  final String? currentUserName;
  final String? currentUserPhotoUrl;
  final String? currentUserHeadline;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PostCommentSheetProvider(
        onSubmit: onSubmit,
        loadComments: loadComments,
        onUpdateComment: onUpdateComment,
        onDeleteComment: onDeleteComment,
        currentUserId: currentUserId,
        currentUserName: currentUserName,
        currentUserPhotoUrl: currentUserPhotoUrl,
        currentUserHeadline: currentUserHeadline,
      )..initialize(),
      child: Consumer<PostCommentSheetProvider>(
        builder: (context, provider, _) {
          final maxHeight = MediaQuery.of(context).size.height * 0.75;

          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comments',
                      style: AppTextStyles.postAuthor,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${provider.comments.length} comment${provider.comments.length == 1 ? '' : 's'}',
                      style: AppTextStyles.postMeta,
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: provider.isLoadingComments
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : provider.comments.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 20),
                                    child: Text(
                                      'No comments yet',
                                      style: AppTextStyles.postMeta,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: provider.comments.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, index) => _buildCommentItem(
                                    context,
                                    provider.comments[index],
                                  ),
                                ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: provider.commentController,
                            textInputAction: TextInputAction.send,
                            minLines: 1,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'Add a comment',
                              hintStyle: AppTextStyles.postMeta,
                              filled: true,
                              fillColor: AppColors.surfaceMuted,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                BorderSide(color: AppColors.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                BorderSide(color: AppColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                const BorderSide(color: AppColors.primary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            onPressed: provider.isSubmitting
                                ? null
                                : () => _submit(context),
                            child: provider.isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : const Text('Send'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final provider = context.read<PostCommentSheetProvider>();
    if (provider.commentController.text.trim().isEmpty || provider.isSubmitting) {
      return;
    }

    final isSuccess = await provider.submitComment();
    if (!context.mounted) return;

    if (isSuccess) {
      FocusScope.of(context).unfocus();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not post comment. Please try again.')),
    );
  }

  Widget _buildCommentItem(BuildContext context, CommentView item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: ClipOval(
            child: item.photoUrl.isNotEmpty
                ? AppCachedImage(
                    imageUrl: item.photoUrl,
                    fit: BoxFit.cover,
                    width: 34,
                    height: 34,
                    errorWidget: (_, __, ___) => _buildInitialAvatar(item),
                  )
                : _buildInitialAvatar(item),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.postMeta.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (item.isOwn || canDeleteAnyComment)
                      InkWell(
                        onTap: () => _showCommentActions(context, item),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            Icons.more_horiz,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                if (item.headline.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.postMeta,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  item.content,
                  style: AppTextStyles.postDescription.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showCommentActions(BuildContext context, CommentView item) async {
    final canEdit = item.isOwn;
    final canDelete = item.isOwn || canDeleteAnyComment;

    if (!canEdit && !canDelete) return;

    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      backgroundColor: AppColors.surface,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 8, bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              if (canEdit)
                ListTile(
                  leading: Icon(
                    Icons.edit_outlined,
                    color: AppColors.textPrimary,
                  ),
                  title: Text(
                    'Edit comment',
                    style: AppTextStyles.postDescription.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('edit'),
                ),
              if (canDelete)
                ListTile(
                  leading:
                      Icon(Icons.delete_outline, color: AppColors.error),
                  title: Text(
                    'Delete comment',
                    style: AppTextStyles.postDescription.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('delete'),
                ),
            ],
          ),
        );
      },
    );

    if (selected == 'edit') {
      await _showEditCommentDialog(context, item);
    } else if (selected == 'delete') {
      await _deleteComment(context, item);
    }
  }

  Future<void> _showEditCommentDialog(
    BuildContext context,
    CommentView item,
  ) async {
    final controller = TextEditingController(text: item.content);

    final updatedText = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit comment'),
          content: TextField(
            controller: controller,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Update your comment',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (updatedText == null || updatedText.isEmpty || updatedText == item.content) {
      return;
    }

    final isSuccess = await context
        .read<PostCommentSheetProvider>()
        .updateComment(item, updatedText);

    if (isSuccess || !context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to update comment')),
    );
  }

  Future<void> _deleteComment(BuildContext context, CommentView item) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Delete comment'),
              content: const Text('Do you want to delete this comment?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete) return;

    final isSuccess =
        await context.read<PostCommentSheetProvider>().deleteComment(item);

    if (isSuccess || !context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to delete comment')),
    );
  }

  Widget _buildInitialAvatar(CommentView item) {
    final initial = item.author.trim().isEmpty
        ? '?'
        : item.author.trim().characters.first.toUpperCase();

    return Container(
      color: AppColors.primary.withValues(alpha: 0.10),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: AppTextStyles.postMeta.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
