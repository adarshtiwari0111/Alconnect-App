import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/features/posts/presentation/widgets/post_card_sections.dart';
import 'package:alconnect/features/posts/presentation/widgets/post_reaction_picker.dart';
import 'package:alconnect/models/post/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../providers/post_comment_sheet_provider.dart';

class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({
    super.key,
    this.initialPost,
    this.postId,
  });

  final PostModel? initialPost;
  final int? postId;

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final PostController _postController = Get.find<PostController>();
  final NavigationController _navigationController =
      Get.find<NavigationController>();
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  final GlobalKey _reactButtonKey = GlobalKey();

  late PostModel _post;
  List<CommentView> _comments = const [];
  List<Map<String, dynamic>> _reactionUsers = const [];
  bool _isLoading = true;
  bool _isSubmittingComment = false;

  String? _selectedReaction;

  @override
  void initState() {
    super.initState();
    _post = widget.initialPost ?? const PostModel();
    _selectedReaction = _post.currentUserReaction;
    _loadData();
  }

  int get _resolvedPostId => widget.postId ?? _post.id;

  String get _currentUserId =>
      (_navigationController.currentUser.value?.id ?? '').trim();

  Future<void> _loadData() async {
    if (_resolvedPostId <= 0) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final results = await Future.wait<dynamic>([
      _postController.fetchPostDetails(postId: _resolvedPostId),
      _postController.fetchCommentsForPost(postId: _resolvedPostId),
      _postController.fetchReactionsForPost(postId: _resolvedPostId),
    ]);

    final fetchedPost = results[0] as PostModel?;
    final rawComments = results[1] as List<Map<String, dynamic>>;
    final reactions = results[2] as List<Map<String, dynamic>>;

    if (!mounted) return;

    setState(() {
      if (fetchedPost != null) {
        _post = fetchedPost;
        _selectedReaction = fetchedPost.currentUserReaction;
      }
      _comments = rawComments
          .map(
            (item) => CommentView.fromJson(
              item,
              currentUserId: _currentUserId,
              currentUserName: _navigationController.currentUser.value?.name,
              currentUserPhotoUrl:
                  _navigationController.currentUser.value?.photoURL,
              currentUserHeadline:
                  _navigationController.currentUser.value?.headline,
            ),
          )
          .toList(growable: false);
      _reactionUsers = reactions;
      _isLoading = false;
    });
  }

  int _safeDecrement(int value) => value > 0 ? value - 1 : 0;

  void _applyLocalReaction(String reactionType) {
    final previousReaction = _selectedReaction;

    var likes = _post.likes;
    var loves = _post.loves;
    var claps = _post.claps;

    if (previousReaction == reactionType) {
      if (reactionType == 'like') likes = _safeDecrement(likes);
      if (reactionType == 'love') loves = _safeDecrement(loves);
      if (reactionType == 'clap') claps = _safeDecrement(claps);
      _selectedReaction = null;
    } else {
      if (previousReaction == 'like') likes = _safeDecrement(likes);
      if (previousReaction == 'love') loves = _safeDecrement(loves);
      if (previousReaction == 'clap') claps = _safeDecrement(claps);

      if (reactionType == 'like') likes += 1;
      if (reactionType == 'love') loves += 1;
      if (reactionType == 'clap') claps += 1;
      _selectedReaction = reactionType;
    }

    _post = _post.copyWith(
      likes: likes,
      loves: loves,
      claps: claps,
      currentUserReaction: _selectedReaction,
    );
  }

  Future<void> _handleReactionTap() async {
    final buttonContext = _reactButtonKey.currentContext;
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
    if (left < 8) left = 8;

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
                  selectedReaction: _selectedReaction,
                  likeCount: _post.likes,
                  clapCount: _post.claps,
                  loveCount: _post.loves,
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

    if (selectedReaction == null) return;

    final previousPost = _post;
    final previousReaction = _selectedReaction;
    final shouldRemove = previousReaction == selectedReaction;

    setState(() {
      _applyLocalReaction(selectedReaction);
    });

    final isSuccess = await _postController.reactToPost(
      postId: _post.id,
      reactionType: selectedReaction,
      remove: shouldRemove,
    );

    if (!mounted) return;

    if (!isSuccess) {
      setState(() {
        _post = previousPost;
        _selectedReaction = previousReaction;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update reaction. Try again.')),
      );
      return;
    }

    _postController.upsertPost(_post);
    final refreshedReactions = await _postController.fetchReactionsForPost(
      postId: _post.id,
    );

    if (!mounted) return;

    setState(() {
      _reactionUsers = refreshedReactions;
    });
  }

  Future<void> _submitComment() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty || _isSubmittingComment || _post.id <= 0) {
      return;
    }

    setState(() {
      _isSubmittingComment = true;
    });

    final newCommentCount = await _postController.addCommentToPost(
      postId: _post.id,
      comment: comment,
      currentCommentCount: _post.totalComments,
    );

    if (!mounted) return;

    if (newCommentCount == null) {
      setState(() {
        _isSubmittingComment = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not add comment. Try again.')),
      );
      return;
    }

    final refreshedComments = await _postController.fetchCommentsForPost(
      postId: _post.id,
    );

    if (!mounted) return;

    final updatedPost = _post.copyWith(totalComments: newCommentCount);
    _postController.upsertPost(updatedPost);

    setState(() {
      _post = updatedPost;
      _commentController.clear();
      _comments = refreshedComments
          .map(
            (item) => CommentView.fromJson(
              item,
              currentUserId: _currentUserId,
              currentUserName: _navigationController.currentUser.value?.name,
              currentUserPhotoUrl:
                  _navigationController.currentUser.value?.photoURL,
              currentUserHeadline:
                  _navigationController.currentUser.value?.headline,
            ),
          )
          .toList(growable: false);
      _isSubmittingComment = false;
    });
  }

  Future<void> _handleShareTap() async {
    final shareText = StringBuffer()
      ..writeln(_post.username.isNotEmpty ? _post.username : 'Unknown User')
      ..writeln(_post.headline)
      ..writeln(_post.description);

    if (_post.postImages.isNotEmpty) {
      shareText.writeln(_post.postImages.first);
    }

    await Clipboard.setData(ClipboardData(text: shareText.toString().trim()));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post copied to clipboard')),
    );
  }

  String _formatCreatedTime(DateTime? dateTime) {
    final createdAt = dateTime?.toLocal();
    if (createdAt == null) return 'Recently';
    return '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildReactionSection() {
    final totalReactions = _post.likes + _post.loves + _post.claps;
    if (totalReactions <= 0) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          'No reactions yet',
          style: AppTextStyles.postMeta,
        ),
      );
    }

    final visibleReactions = _reactionUsers.take(5).toList(growable: false);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reactions',
            style: AppTextStyles.textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$totalReactions people reacted',
            style: AppTextStyles.postMeta,
          ),
          const SizedBox(height: 12),
          ...visibleReactions.map((reaction) {
            final user = reaction['user'] as Map<String, dynamic>?;
            final name = (user?['name'] ?? 'Someone').toString();
            final headline = (user?['headline'] ?? '').toString();
            final type = (reaction['type'] ?? 'LIKE').toString();
            final photoUrl = (user?['photoURL'] ?? '').toString();

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.surfaceMuted,
                    backgroundImage:
                        photoUrl.isNotEmpty
                            ? cachedNetworkImageProvider(photoUrl)
                            : null,
                    child: photoUrl.isEmpty
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: AppTextStyles.postAuthor,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.postAuthor,
                        ),
                        if (headline.isNotEmpty)
                          Text(
                            headline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.postMeta,
                          ),
                      ],
                    ),
                  ),
                  PostReactionBadge(
                    reactionType: type,
                    size: 14,
                    padding: 6,
                  ),
                ],
              ),
            );
          }),
          if (_reactionUsers.length > visibleReactions.length)
            Text(
              '+${_reactionUsers.length - visibleReactions.length} more',
              style: AppTextStyles.postMeta,
            ),
        ],
      ),
    );
  }

  Widget _buildCommentComposer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              focusNode: _commentFocusNode,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Add a comment',
                filled: true,
                fillColor: AppColors.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: _isSubmittingComment ? null : _submitComment,
            child: _isSubmittingComment
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Post'),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsList() {
    if (_comments.isEmpty) {
      return Center(
        child: Text(
          'No comments yet',
          style: AppTextStyles.postMeta,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: _comments.length,
      separatorBuilder: (_, __) => Divider(color: AppColors.border),
      itemBuilder: (context, index) {
        final item = _comments[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.surfaceMuted,
              backgroundImage:
                  item.photoUrl.isNotEmpty
                      ? cachedNetworkImageProvider(item.photoUrl)
                      : null,
              child: item.photoUrl.isEmpty
                  ? Text(
                      item.author.isNotEmpty ? item.author[0].toUpperCase() : '?',
                      style: AppTextStyles.postAuthor,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.author,
                    style: AppTextStyles.postAuthor,
                  ),
                  if (item.headline.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        item.headline,
                        style: AppTextStyles.postMeta,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    item.content,
                    style: AppTextStyles.postDescription,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text('Post'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _resolvedPostId <= 0
              ? Center(
                  child: Text(
                    'Post not found',
                    style: AppTextStyles.postMeta,
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          Container(
                            color: AppColors.surface,
                            child: Column(
                              children: [
                                PostCardHeaderSection(
                                  post: _post,
                                  createdTime: _formatCreatedTime(_post.createdAt),
                                ),
                                PostCardMediaSection(postImages: _post.postImages),
                                const SizedBox(height: 10),
                                PostCardStatsSection(
                                  totalReactions:
                                      _post.likes + _post.loves + _post.claps,
                                  totalComments: _post.totalComments,
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  width: double.infinity,
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                const SizedBox(height: 10),
                                PostCardActionsSection(
                                  reactButtonKey: _reactButtonKey,
                                  currentUserReaction: _selectedReaction,
                                  onReactTap: _handleReactionTap,
                                  onCommentTap: () {
                                    _commentFocusNode.requestFocus();
                                  },
                                  onShareTap: _handleShareTap,
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  height: 8,
                                  color: AppColors.surfaceMuted,
                                ),
                              ],
                            ),
                          ),
                          _buildReactionSection(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                            child: Text(
                              'Comments',
                              style: AppTextStyles.textTheme.titleMedium?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.42,
                            child: _buildCommentsList(),
                          ),
                        ],
                      ),
                    ),
                    _buildCommentComposer(),
                  ],
                ),
    );
  }
}