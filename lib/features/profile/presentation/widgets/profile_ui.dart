import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/core/widgets/shimmer_loading.dart';
import 'package:alconnect/models/post/post_model.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:flutter/material.dart';

/// Theme-aware palette for profile screens (follows [Theme.of(context)]).
@immutable
class ProfileTheme {
  const ProfileTheme({
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
  });

  factory ProfileTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ProfileTheme(
      surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      surfaceMuted:
          isDark ? AppColors.darkSurfaceMuted : AppColors.lightSurfaceMuted,
      textPrimary:
          isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      textSecondary:
          isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      border: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }

  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
}

class ProfileSurfaceCard extends StatelessWidget {
  const ProfileSurfaceCard({
    super.key,
    required this.theme,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 12),
    this.clipToBorder = false,
  });

  final ProfileTheme theme;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final bool clipToBorder;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.black12,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: clipToBorder
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: content,
              )
            : content,
      ),
    );
  }
}

class ProfileSectionHeader extends StatelessWidget {
  const ProfileSectionHeader({
    super.key,
    required this.theme,
    required this.title,
    this.trailing,
    this.onEdit,
    this.onAdd,
  });

  final ProfileTheme theme;
  final String title;
  final Widget? trailing;
  final VoidCallback? onEdit;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.titleMedium(color: theme.textPrimary),
          ),
        ),
        if (trailing != null)
          trailing!
        else ...[
          if (onAdd != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 30),
              onPressed: onAdd,
              icon: Icon(Icons.add, size: 20, color: theme.textSecondary),
            ),
          if (onEdit != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined,
                  size: 18, color: AppColors.primary),
            ),
        ],
      ],
    );
  }
}

class ProfileViewAllLink extends StatelessWidget {
  const ProfileViewAllLink({
    super.key,
    required this.label,
    this.onTap,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: AppColors.accent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyBold(color: AppColors.accent),
            ),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

class ProfilePageSkeleton extends StatelessWidget {
  const ProfilePageSkeleton({
    super.key,
    required this.theme,
    this.showBackAppBar = true,
  });

  final ProfileTheme theme;
  final bool showBackAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.surfaceMuted,
      extendBodyBehindAppBar: showBackAppBar,
      appBar: showBackAppBar
          ? AppBar(
              backgroundColor: AppColors.transparent,
              elevation: 0,
              foregroundColor: AppColors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => Navigator.maybePop(context),
              ),
            )
          : null,
      body: SafeArea(
        top: !showBackAppBar,
        bottom: false,
        child: AppShimmer(
          child: ListView(
            padding: const EdgeInsets.only(top: 0, bottom: 24),
            children: [
              ProfileSurfaceCard(
                theme: theme,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: EdgeInsets.zero,
                clipToBorder: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.primaryLight,
                                AppColors.pastelPink,
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          bottom: -40,
                          child: CircleAvatar(
                            radius: 48,
                            backgroundColor: theme.surface,
                            child: const ShimmerBone(
                              width: 88,
                              height: 88,
                              borderRadius: 44,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ShimmerBone(
                            width: 220,
                            height: 18,
                            borderRadius: 6,
                          ),
                          const SizedBox(height: 10),
                          const ShimmerBone(
                            width: 180,
                            height: 12,
                            borderRadius: 6,
                          ),
                          const SizedBox(height: 6),
                          const ShimmerBone(
                            width: 140,
                            height: 12,
                            borderRadius: 6,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: const [
                              Expanded(
                                child: ShimmerBone(
                                  height: 44,
                                  borderRadius: 22,
                                ),
                              ),
                              SizedBox(width: 10),
                              ShimmerBone(
                                width: 48,
                                height: 44,
                                borderRadius: 22,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: const [
                    Expanded(
                      child: ShimmerBone(height: 72, borderRadius: 16),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ShimmerBone(height: 72, borderRadius: 16),
                    ),
                  ],
                ),
              ),
              ProfileSurfaceCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerBone(width: 120, height: 14, borderRadius: 6),
                    SizedBox(height: 12),
                    ShimmerBone(width: double.infinity, height: 12, borderRadius: 6),
                    SizedBox(height: 8),
                    ShimmerBone(width: 260, height: 12, borderRadius: 6),
                    SizedBox(height: 8),
                    ShimmerBone(width: 200, height: 12, borderRadius: 6),
                  ],
                ),
              ),
              ProfileSurfaceCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerBone(width: 80, height: 14, borderRadius: 6),
                    SizedBox(height: 12),
                    ShimmerBone(width: double.infinity, height: 160, borderRadius: 12),
                    SizedBox(height: 10),
                    ShimmerBone(width: double.infinity, height: 12, borderRadius: 6),
                    SizedBox(height: 8),
                    ShimmerBone(width: 180, height: 12, borderRadius: 6),
                  ],
                ),
              ),
              ProfileSurfaceCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerBone(width: 150, height: 14, borderRadius: 6),
                    SizedBox(height: 12),
                    ShimmerBone(width: double.infinity, height: 10, borderRadius: 6),
                    SizedBox(height: 8),
                    ShimmerBone(width: 280, height: 10, borderRadius: 6),
                    SizedBox(height: 8),
                    ShimmerBone(width: 240, height: 10, borderRadius: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileBadgeChip extends StatelessWidget {
  const ProfileBadgeChip({
    super.key,
    required this.label,
    this.outlined = false,
  });

  final String label;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : AppColors.chipPurpleBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: outlined ? AppColors.border : AppColors.primaryLight,
          width: outlined ? 1 : 0.5,
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.chip(
          color: outlined ? AppColors.textSecondary : AppColors.chipPurpleText,
        ),
      ),
    );
  }
}

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.theme,
    required this.user,
    required this.photoUrl,
    required this.coverImageUrl,
    required this.hasValidPhoto,
    required this.hasValidCover,
    required this.isOwnProfile,
    required this.isUpdatingPhoto,
    required this.isUpdatingCover,
    required this.onPhotoTap,
    required this.onCoverTap,
    required this.onEditProfile,
    required this.onMore,
    required this.onConnect,
    required this.isConnectLoading,
    required this.connectLabel,
    required this.canConnect,
    this.isPendingSent = false,
    this.onWithdraw,
    this.isWithdrawLoading = false,
    this.isConnected = false,
    this.onDisconnect,
    this.isDisconnectLoading = false,
    this.isCoverShimmer = false,
  });

  final ProfileTheme theme;
  final UserApp? user;
  final String photoUrl;
  final String coverImageUrl;
  final bool hasValidPhoto;
  final bool hasValidCover;
  final bool isOwnProfile;
  final bool isUpdatingPhoto;
  final bool isUpdatingCover;
  final VoidCallback? onPhotoTap;
  final VoidCallback? onCoverTap;
  final VoidCallback? onEditProfile;
  final VoidCallback? onMore;
  final VoidCallback? onConnect;
  final bool isConnectLoading;
  final String connectLabel;
  final bool canConnect;
  final bool isPendingSent;
  final VoidCallback? onWithdraw;
  final bool isWithdrawLoading;
  final bool isConnected;
  final VoidCallback? onDisconnect;
  final bool isDisconnectLoading;
  final bool isCoverShimmer;

  @override
  Widget build(BuildContext context) {
    final location = [
      user?.city,
      user?.state,
      user?.country,
    ].where((s) => s != null && s.trim().isNotEmpty && s != 'Nill').join(', ');

    final badges = <String>[
      if (user?.role.trim().isNotEmpty == true &&
          user!.role.toLowerCase() != 'nill')
        _formatRole(user!.role),
    ];

    return ProfileSurfaceCard(
      theme: theme,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: EdgeInsets.zero,
      clipToBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Stack(
                fit: StackFit.passthrough,
                children: [
                  if (isCoverShimmer)
                    AppShimmer(
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primaryLight,
                              AppColors.pastelPink,
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: hasValidCover
                          ? BoxDecoration(
                              image: DecorationImage(
                                image: cachedNetworkImageProvider(coverImageUrl)!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.primaryLight,
                                  AppColors.pastelPink,
                                ],
                              ),
                            ),
                    ),
                  if (isOwnProfile)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: isUpdatingCover ? null : onCoverTap,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: isUpdatingCover
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 18,
                                  color: AppColors.white,
                                ),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned(
                left: 16,
                bottom: -40,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: theme.surface,
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: theme.surfaceMuted,
                        backgroundImage: hasValidPhoto
                            ? cachedNetworkImageProvider(photoUrl)
                            : const AssetImage('assets/images/profile_1.jpeg')
                                as ImageProvider,
                      ),
                    ),
                    if (isOwnProfile)
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: GestureDetector(
                          onTap: isUpdatingPhoto ? null : onPhotoTap,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: theme.surface, width: 2),
                            ),
                            child: isUpdatingPhoto
                                ? SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: theme.surface,
                                    ),
                                  )
                                : Icon(Icons.camera_alt,
                                    size: 12, color: theme.surface),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          Text(
                            user?.name.isNotEmpty == true
                                ? user!.name
                                : 'Unknown User',
                            style: AppTextStyles.titleLarge(
                              color: theme.textPrimary,
                            ),
                            maxLines: 2,
                          ),
                          if (user?.isVerified == true)
                            const Icon(Icons.verified_rounded,
                                size: 18, color: AppColors.verified),
                        ],
                      ),
                    ),
                    if (!isOwnProfile && onMore != null)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        onPressed: onMore,
                        icon: Icon(Icons.more_vert, color: theme.textSecondary),
                      ),
                  ],
                ),
                if (badges.isNotEmpty || isOwnProfile) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final badge in badges)
                        ProfileBadgeChip(label: badge),
                      // if (isOwnProfile)
                      //   ProfileBadgeChip(label: '+ Add Badge', outlined: true),
                    ],
                  ),
                ],
                if (_hasText(user?.headline)) ...[
                  const SizedBox(height: 10),
                  Text(
                    user!.headline,
                    style: AppTextStyles.body(color: theme.textPrimary),
                  ),
                ],
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 16, color: theme.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: AppTextStyles.helper(
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (_hasText(user?.linkedin)) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.link, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          user!.linkedin,
                          style: AppTextStyles.helper(color: AppColors.primary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (isOwnProfile) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onEditProfile,
                          style: AppButtonStyles.pillOutline(
                            foregroundColor: AppColors.primary,
                            borderColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          icon: Icon(Icons.edit_outlined,
                              size: 16, color: AppColors.primary),
                          label: const Text('Edit Profile'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: onMore,
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: theme.textPrimary,
                          borderColor: theme.border,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          minimumSize: const Size(48, 44),
                        ),
                        child: Icon(Icons.more_horiz, color: theme.textPrimary),
                      ),
                    ] else if (isConnected) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: null,
                          style: AppButtonStyles.pillOutline(
                            foregroundColor: AppColors.primary,
                            borderColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: Text(connectLabel),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed:
                            isDisconnectLoading ? null : onDisconnect,
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: theme.textPrimary,
                          borderColor: theme.border,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          minimumSize: const Size(48, 44),
                        ),
                        child: isDisconnectLoading
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Text('Disconnect'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {},
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: theme.textPrimary,
                          borderColor: theme.border,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          minimumSize: const Size(48, 44),
                        ),
                        child: Icon(Icons.chat_bubble_outline,
                            color: theme.textPrimary),
                      ),
                    ] else if (isPendingSent) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: null,
                          style: AppButtonStyles.pillMuted(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text('Request Sent'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed:
                            isWithdrawLoading ? null : onWithdraw,
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: theme.textPrimary,
                          borderColor: theme.border,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          minimumSize: const Size(48, 44),
                        ),
                        child: isWithdrawLoading
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Text('Withdraw'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {},
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: theme.textPrimary,
                          borderColor: theme.border,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          minimumSize: const Size(48, 44),
                        ),
                        child: Icon(Icons.chat_bubble_outline,
                            color: theme.textPrimary),
                      ),
                    ] else ...[
                      Expanded(
                        child: canConnect
                            ? ElevatedButton(
                                onPressed:
                                    isConnectLoading ? null : onConnect,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.white,
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10),
                                  elevation: 0,
                                  minimumSize:
                                      const Size(double.infinity, 44),
                                ),
                                child: isConnectLoading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : Text(connectLabel),
                              )
                            : OutlinedButton(
                                onPressed: null,
                                style: AppButtonStyles.pillOutline(
                                  foregroundColor: theme.textSecondary,
                                  borderColor: theme.border,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10),
                                ),
                                child: Text(connectLabel),
                              ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {},
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: theme.textPrimary,
                          borderColor: theme.border,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          minimumSize: const Size(48, 44),
                        ),
                        child: Icon(Icons.chat_bubble_outline,
                            color: theme.textPrimary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileConnectionsStatCard extends StatelessWidget {
  const ProfileConnectionsStatCard({
    super.key,
    required this.theme,
    required this.count,
    this.growthThisMonth,
    this.isLoading = false,
    this.onTap,
  });

  final ProfileTheme theme;
  final int count;
  final int? growthThisMonth;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: ProfileSurfaceCard(
            theme: theme,
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 28,
                  height: 3,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.people_outline,
                        size: 18, color: theme.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'Connections',
                      style: AppTextStyles.helper(color: theme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (isLoading)
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                else
                  Text(
                    '$count',
                    style: AppTextStyles.titleLarge(color: theme.textPrimary),
                  ),
                if (!isLoading &&
                    growthThisMonth != null &&
                    growthThisMonth! > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    '↑ $growthThisMonth this month',
                    style: AppTextStyles.helper(color: AppColors.secondary),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileEducationStatCard extends StatelessWidget {
  const ProfileEducationStatCard({
    super.key,
    required this.theme,
    required this.user,
  });

  final ProfileTheme theme;
  final UserApp? user;

  @override
  Widget build(BuildContext context) {
    final educationList = user?.resolvedEducations
            .where((e) => e.hasContent)
            .toList() ??
        const <ProfileEducation>[];
    final education =
        educationList.isNotEmpty ? educationList.first : null;
    final degree = education?.degree.isNotEmpty == true
        ? education!.degree
        : user?.degree;
    final field = education?.fieldOfStudy.isNotEmpty == true
        ? education!.fieldOfStudy
        : user?.department;
    final batch = education?.endYear.isNotEmpty == true
        ? education!.endYear
        : user?.batch;
    final institute = user?.instituteId.trim() ?? '';
    final school = education?.school.isNotEmpty == true
        ? education!.school
        : (institute.isNotEmpty && institute.toLowerCase() != 'nill'
            ? institute
            : '');
    final batchLabel = educationBatchLabel(
      education ??
          ProfileEducation(
            degree: user?.degree ?? '',
            fieldOfStudy: user?.department ?? '',
            endYear: batch ?? '',
          ),
    );

    return Expanded(
      child: ProfileSurfaceCard(
        theme: theme,
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                school.isNotEmpty ? school[0].toUpperCase() : 'M',
                style: AppTextStyles.titleSmall(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    school.isNotEmpty ? school : 'Education',
                    style: AppTextStyles.bodyBold(color: theme.textPrimary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_joinNonEmpty([degree, field], ' • ').isNotEmpty)
                    Text(
                      _joinNonEmpty([degree, field], ' • '),
                      style: AppTextStyles.helper(color: theme.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (batchLabel.isNotEmpty)
                    Text(
                      batchLabel,
                      style: AppTextStyles.helper(color: theme.textSecondary),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileAboutCard extends StatefulWidget {
  const ProfileAboutCard({
    super.key,
    required this.theme,
    required this.text,
    this.onEdit,
  });

  final ProfileTheme theme;
  final String text;
  final VoidCallback? onEdit;

  @override
  State<ProfileAboutCard> createState() => _ProfileAboutCardState();
}

class _ProfileAboutCardState extends State<ProfileAboutCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final canExpand = widget.text.length > 120;

    return ProfileSurfaceCard(
      theme: widget.theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileSectionHeader(
            theme: widget.theme,
            title: 'About Me',
            onEdit: widget.onEdit,
          ),
          // const SizedBox(height: 5),
          Text(
            widget.text,
            maxLines: _expanded ? null : 4,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: AppTextStyles.body(color: widget.theme.textSecondary),
          ),
          if (canExpand && !_expanded)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _expanded = true),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: AppColors.accent,
                ),
                child: Text(
                  '...more',
                  style: AppTextStyles.bodyBold(color: AppColors.accent),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProfileJourneyTile extends StatelessWidget {
  const ProfileJourneyTile({
    super.key,
    required this.theme,
    required this.leadingLabel,
    required this.title,
    required this.subtitle,
    required this.dateLine,
    this.description,
    this.leadingIsCircle = false,
    this.subtitleBold = false,
  });

  final ProfileTheme theme;
  final String leadingLabel;
  final String title;
  final String subtitle;
  final String dateLine;
  final String? description;
  final bool leadingIsCircle;
  final bool subtitleBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.surfaceMuted,
              shape: leadingIsCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius:
                  leadingIsCircle ? null : BorderRadius.circular(8),
              border: Border.all(color: theme.border),
            ),
            alignment: Alignment.center,
            child: Text(
              leadingLabel,
              style: AppTextStyles.titleSmall(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dateLine.isNotEmpty)
                  Text(
                    dateLine,
                    style: AppTextStyles.helper(color: AppColors.primary),
                  ),
                Text(
                  title,
                  style: AppTextStyles.bodyBold(color: theme.textPrimary),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: subtitleBold
                        ? AppTextStyles.bodyBold(color: theme.textPrimary)
                        : AppTextStyles.body(color: theme.textSecondary),
                  ),
                if (description != null && description!.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      description!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.helper(color: theme.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileActivityPreview extends StatelessWidget {
  const ProfileActivityPreview({
    super.key,
    required this.theme,
    required this.post,
    required this.userName,
    required this.userPhoto,
    this.subtitle,
    this.showAlumniBadge = false,
  });

  final ProfileTheme theme;
  final PostModel post;
  final String userName;
  final String userPhoto;
  final String? subtitle;
  final bool showAlumniBadge;

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        post.postImages.isNotEmpty ? post.postImages.first : null;
    final reactions = post.likes + post.loves + post.claps;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              post.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body(color: theme.textSecondary),
            ),
          ),
        if (imageUrl != null && imageUrl.isNotEmpty) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AppCachedImage(
              imageUrl: imageUrl,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ],
        if (reactions > 0 || post.totalComments > 0) ...[
          const SizedBox(height: 8),
          Text(
            [
              if (reactions > 0) '$reactions reactions',
              if (post.totalComments > 0) '${post.totalComments} comments',
            ].join(' · '),
            style: AppTextStyles.helper(color: theme.textSecondary),
          ),
        ],
      ],
    );
  }
}

class ProfileCreatePostButton extends StatelessWidget {
  const ProfileCreatePostButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: AppButtonStyles.pillOutline(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Create a post'),
      ),
    );
  }
}

class ProfileClubEntry {
  const ProfileClubEntry({
    required this.name,
    required this.role,
    this.isCoreMember = false,
  });

  final String name;
  final String role;
  final bool isCoreMember;
}

class ProfileClubsCard extends StatelessWidget {
  const ProfileClubsCard({
    super.key,
    required this.theme,
    required this.clubs,
    this.onAdd,
    this.onEdit,
    this.onViewAll,
  });

  final ProfileTheme theme;
  final List<ProfileClubEntry> clubs;
  final VoidCallback? onAdd;
  final VoidCallback? onEdit;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileSectionHeader(
            theme: theme,
            title: 'Clubs & Committees',
            onAdd: onAdd,
            onEdit: onEdit,
          ),
          const SizedBox(height: 8),
          if (clubs.isEmpty)
            Text(
              'Add clubs and committees you are part of.',
              style: AppTextStyles.body(color: theme.textSecondary),
            )
          else
            ...clubs.map(
              (club) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: theme.surfaceMuted,
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.border),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        club.name.isNotEmpty
                            ? club.name[0].toUpperCase()
                            : 'C',
                        style: AppTextStyles.titleSmall(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        club.name,
                        style: AppTextStyles.body(color: theme.textPrimary),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: club.isCoreMember
                            ? AppColors.chipPurpleBg
                            : AppColors.infoBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        club.role,
                        style: AppTextStyles.chip(
                          color: club.isCoreMember
                              ? AppColors.chipPurpleText
                              : AppColors.infoText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (clubs.length > 2 && onViewAll != null)
            ProfileViewAllLink(label: 'View all', onTap: onViewAll),
        ],
      ),
    );
  }
}

class ProfileAchievementEntry {
  const ProfileAchievementEntry({
    required this.icon,
    required this.title,
  });

  final String icon;
  final String title;
}

class ProfileAchievementsCard extends StatelessWidget {
  const ProfileAchievementsCard({
    super.key,
    required this.theme,
    required this.achievements,
    this.onAdd,
    this.onEdit,
    this.onViewAll,
  });

  final ProfileTheme theme;
  final List<ProfileAchievementEntry> achievements;
  final VoidCallback? onAdd;
  final VoidCallback? onEdit;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileSectionHeader(
            theme: theme,
            title: 'Achievements',
            onAdd: onAdd,
            onEdit: onEdit,
          ),
          const SizedBox(height: 8),
          if (achievements.isEmpty)
            Text(
              'Highlight awards, rankings, and milestones.',
              style: AppTextStyles.body(color: theme.textSecondary),
            )
          else
            ...achievements.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.icon, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.title,
                        style: AppTextStyles.body(color: theme.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (achievements.length > 2 && onViewAll != null)
            ProfileViewAllLink(label: 'View all', onTap: onViewAll),
        ],
      ),
    );
  }
}

String _formatRole(String role) {
  if (role.isEmpty) return role;
  return role[0].toUpperCase() + role.substring(1).toLowerCase();
}

bool _hasText(String? value) {
  if (value == null) return false;
  final trimmed = value.trim();
  return trimmed.isNotEmpty && trimmed.toLowerCase() != 'nill';
}

String _joinNonEmpty(List<String?> parts, String sep) {
  return parts
      .where((p) => p != null && p.trim().isNotEmpty && p != 'Nill')
      .map((p) => p!.trim())
      .join(sep);
}

String experienceDateLine(ProfileExperience item) {
  final end = item.isCurrent ? 'Present' : item.endDate;
  return _joinNonEmpty([item.startDate, end], ' - ');
}

String educationDateLine(ProfileEducation item) {
  final parsed = parseProfileEducationYears(item);
  if (parsed.start != null && parsed.end != null) {
    return '${parsed.start} - ${parsed.end}';
  }
  if (parsed.start != null) return '${parsed.start}';
  if (parsed.end != null) return '${parsed.end}';
  return _joinNonEmpty([item.startYear, item.endYear], ' - ');
}

String educationBatchLabel(ProfileEducation item) {
  final parsed = parseProfileEducationYears(item);
  final endYear = parsed.end ?? parseEducationYearValue(item.endYear);
  if (endYear != null) return 'Batch of $endYear';
  if (item.endYear.trim().isNotEmpty) return 'Batch of ${item.endYear.trim()}';
  return '';
}
