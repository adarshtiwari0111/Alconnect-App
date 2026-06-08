import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/open_user_profile.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/models/post/post_model.dart';
import 'package:video_player/video_player.dart';

class PostCardHeaderSection extends StatelessWidget {
  const PostCardHeaderSection({
    super.key,
    required this.post,
    required this.createdTime,
  });

  final PostModel post;
  final String createdTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => openUserProfile(
              post.userId,
              name: post.username.trim().isEmpty ? 'Unknown User' : post.username,
              photoUrl:
                  post.userPhotoUrl == 'Nill' ? '' : post.userPhotoUrl,
              headline: post.headline,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primarySurface.withValues(alpha: 0.45),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      width: 1.5,
                    ),
                  ),
                  child: AppCachedAvatar(
                    imageUrl: post.userPhotoUrl == 'Nill' ? '' : post.userPhotoUrl,
                    radius: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              post.username.trim().isEmpty
                                  ? 'Unknown User'
                                  : post.username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSmall(),
                            ),
                          ),
                          Icon(
                            Icons.more_vert,
                            color: AppColors.textPrimary,
                          ),
                        ],
                      ),
                      Text(
                        post.headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style:
                            AppTextStyles.helper(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            '$createdTime - ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.helper(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Icon(
                            Iconsax.global,
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            post.description,
            style: AppTextStyles.body(color: AppColors.textPrimary)
                .copyWith(height: 1.45),
          ),
          if (post.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: post.tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.chipPurpleBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tag,
                        style: AppTextStyles.style(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.chipPurpleText,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class PostCardMediaSection extends StatelessWidget {
  const PostCardMediaSection({
    super.key,
    required this.postImages,
    this.postVideos = const [],
  });

  final List<String> postImages;
  final List<String> postVideos;

  bool _isVideoUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('/video/upload/') ||
      lower.contains('%2fvideo%2f') ||
      lower.contains('.mp4') ||
      lower.contains('.mov') ||
      lower.contains('.webm') ||
      lower.contains('.m3u8') ||
      lower.contains('mime=video') ||
      lower.contains('contenttype=video') ||
      lower.contains('video/');
  }

  @override
  Widget build(BuildContext context) {
    final media = <String>[...postImages, ...postVideos];
    if (media.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: [
        SizedBox(
          height: 300,
          child: PageView.builder(
            physics: const PageScrollPhysics(),
            itemCount: media.length,
            itemBuilder: (context, index) {
              final item = media[index];

              if (_isVideoUrl(item)) {
                return _PostVideoPlayer(url: item);
              }

              return CachedNetworkImage(
                imageUrl: item,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) => Container(
                  color: AppColors.surfaceMuted,
                  alignment: Alignment.center,
                  child: Icon(
                    Iconsax.image,
                    size: 32,
                    color: AppColors.textSecondary,
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.surfaceMuted,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.image,
                        size: 32,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Image unavailable',
                        style: AppTextStyles.helper(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (media.length > 1)
          Positioned(
            right: 15,
            top: 15,
            child: Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.grey,
              ),
              child: const Center(
                child: Icon(Iconsax.image),
              ),
            ),
          ),
      ],
    );
  }
}

class PostCardStatsSection extends StatelessWidget {
  const PostCardStatsSection({
    super.key,
    required this.totalReactions,
    required this.totalComments,
  });

  final int totalReactions;
  final int totalComments;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Row(
        children: [
          const _ReactBadge(bgColor: AppColors.reactionLike, image: 'thumbs_up.png'),
          Transform.translate(
            offset: const Offset(-8, 0),
            child: const _ReactBadge(
              bgColor: AppColors.reactionLove,
              image: 'love.png',
            ),
          ),
          Transform.translate(
            offset: const Offset(-16, 0),
            child: const _ReactBadge(
              bgColor: AppColors.reactionAmber,
              image: 'insightful.png',
            ),
          ),
          Text(
            totalReactions.toString(),
            style: AppTextStyles.body(color: AppColors.textPrimary),
          ),
          const Spacer(),
          Text(
            '$totalComments comments',
            style: AppTextStyles.helper(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _PostVideoPlayer extends StatefulWidget {
  const _PostVideoPlayer({required this.url});

  final String url;

  @override
  State<_PostVideoPlayer> createState() => _PostVideoPlayerState();
}

class _PostVideoPlayerState extends State<_PostVideoPlayer> {
  VideoPlayerController? _controller;
  bool _hasInitError = false;
  bool _isMuted = true;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  Future<void> _initializeController() async {
    _hasInitError = false;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;

    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(_isMuted ? 0 : 1);
      if (mounted) {
        setState(() {});
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasInitError = true;
        });
      }
      controller.dispose();
      _controller = null;
    }
  }

  Future<void> _toggleMute() async {
    final controller = _controller;
    if (controller == null) return;

    final nextMuted = !_isMuted;
    await controller.setVolume(nextMuted ? 0 : 1);
    if (mounted) {
      setState(() {
        _isMuted = nextMuted;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (_hasInitError) {
      return Container(
        color: AppColors.surfaceMuted,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.videocam_off_outlined,
                color: AppColors.textSecondary,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                'Could not load video',
                style: AppTextStyles.postMeta,
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _initializeController,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller == null || !controller.value.isInitialized) {
      return Container(
        color: AppColors.surfaceMuted,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
            });
          },
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.textPrimary.withValues(alpha: 0.55),
              shape: BoxShape.circle,
            ),
            child: Icon(
              controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
              color: AppColors.surface,
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Material(
            color: AppColors.textPrimary.withValues(alpha: 0.55),
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: _toggleMute,
              icon: Icon(
                _isMuted ? Icons.volume_off : Icons.volume_up,
                color: AppColors.surface,
                size: 20,
              ),
            ),
          ),
        ),
        if (controller.value.isBuffering)
          const Center(child: CircularProgressIndicator()),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: VideoProgressIndicator(
            controller,
            allowScrubbing: true,
            colors: VideoProgressColors(
              playedColor: AppColors.primary,
              bufferedColor: AppColors.surface.withValues(alpha: 0.5),
              backgroundColor: AppColors.textSecondary.withValues(alpha: 0.3),
            ),
          ),
        ),
      ],
    );
  }
}

class PostCardActionsSection extends StatelessWidget {
  const PostCardActionsSection({
    super.key,
    required this.reactButtonKey,
    required this.currentUserReaction,
    required this.onReactTap,
    required this.onCommentTap,
    required this.onShareTap,
  });

  final Key reactButtonKey;
  final String? currentUserReaction;
  final VoidCallback onReactTap;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionItem(
            itemKey: reactButtonKey,
            icon: Icons.thumb_up_alt_outlined,
            title: 'React',
            onTap: onReactTap,
            currentReaction: currentUserReaction,
          ),
        ),
        Expanded(
          child: _ActionItem(
            icon: Icons.comment_outlined,
            title: 'Comment',
            onTap: onCommentTap,
          ),
        ),
        Expanded(
          child: _ActionItem(
            icon: Icons.send,
            title: 'Share',
            onTap: onShareTap,
          ),
        ),
      ],
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    this.itemKey,
    required this.icon,
    required this.title,
    required this.onTap,
    this.currentReaction,
  });

  final Key? itemKey;
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? currentReaction;

  Color _getReactionColor() {
    if (currentReaction == null) {
      return AppColors.textSecondary;
    }

    switch (currentReaction?.toLowerCase()) {
      case 'like':
        return AppColors.info;
      case 'love':
        return AppColors.danger;
      case 'clap':
        return AppColors.reactionAmberDark;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getReactionIcon() {
    if (currentReaction == null) {
      return icon;
    }

    switch (currentReaction?.toLowerCase()) {
      case 'like':
        return Icons.thumb_up;
      case 'love':
        return Icons.favorite;
      case 'clap':
        return Icons.lightbulb;
      default:
        return icon;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = _getReactionColor();
    final displayIcon = _getReactionIcon();

    return InkWell(
      key: itemKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(displayIcon, color: iconColor, size: 20),
            const SizedBox(width: 6),
            Text(
              title,
              style: AppTextStyles.helper(color: iconColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular reaction icon badge (like / love / insightful).
class PostReactionBadge extends StatelessWidget {
  const PostReactionBadge({
    super.key,
    required this.reactionType,
    this.size = 10,
    this.padding = 5,
  });

  final String reactionType;
  final double size;
  final double padding;

  (String image, Color bgColor) get _style {
    switch (reactionType.toUpperCase()) {
      case 'LOVE':
        return ('love.png', AppColors.reactionLove);
      case 'CLAP':
        return ('insightful.png', AppColors.reactionInsightful);
      default:
        return ('thumbs_up.png', AppColors.reactionLike);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (image, bgColor) = _style;
    return Container(
      padding: EdgeInsets.all(padding),
      // decoration: BoxDecoration(
      //   // color: bgColor,
      //   // shape: BoxShape.circle,
      //   // border: Border.all(width: 2, color: AppColors.surface),
      // ),
      child: Image.asset(
        'assets/images/$image',
        width: size,
        height: size,
      ),
    );
  }
}

class _ReactBadge extends StatelessWidget {
  const _ReactBadge({
    required this.image,
    required this.bgColor,
  });

  final String image;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(width: 2, color: AppColors.surface),
      ),
      child: Image.asset(
        'assets/images/$image',
        width: 10,
        height: 10,
      ),
    );
  }
}
