import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/core/widgets/shimmer_loading.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/profile/presentation/pages/profile_screen.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Theme-aware palette for the navigation drawer.
@immutable
class DrawerThemeColors {
  const DrawerThemeColors({
    required this.surface,
    required this.promoSurface,
    required this.promoIconSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.error,
  });

  factory DrawerThemeColors.of(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);
    final colorScheme = theme.colorScheme;

    return DrawerThemeColors(
      surface: theme.drawerTheme.backgroundColor ??
          (isDark ? AppColors.darkSurface : AppColors.lightSurface),
      promoSurface:
          isDark ? AppColors.darkSurfaceMuted : AppColors.primarySurface,
      promoIconSurface: isDark
          ? colorScheme.primary.withValues(alpha: 0.18)
          : AppColors.pastelPink,
      textPrimary: theme.textTheme.titleMedium?.color ??
          (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      textSecondary: theme.textTheme.bodySmall?.color ??
          (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
      border: theme.dividerColor,
      error: colorScheme.error,
    );
  }

  final Color surface;
  final Color promoSurface;
  final Color promoIconSurface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color error;
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _showComingSoon(BuildContext context, String feature) {
    final colors = DrawerThemeColors.of(context);
    Get.back();
    Get.snackbar(
      'Coming Soon',
      '$feature is coming soon!',
      backgroundColor: colors.promoSurface,
      colorText: Theme.of(context).colorScheme.primary,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  bool _hasValidPhoto(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.toLowerCase() != 'nill';
  }

  bool _hasValidCover(String? url) => _hasValidPhoto(url);

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final colors = DrawerThemeColors.of(context);
    final drawerTheme = Theme.of(context).drawerTheme;

    return Drawer(
      backgroundColor: drawerTheme.backgroundColor ?? colors.surface,
      surfaceTintColor: drawerTheme.surfaceTintColor ?? AppColors.transparent,
      shape: drawerTheme.shape,
      width: MediaQuery.of(context).size.width * 0.82,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      final user = nav.currentUser.value;
                      final loading = nav.isDrawerProfileLoading.value;

                      if (user == null) {
                        if (loading) {
                          return _DrawerProfileHeaderSkeleton(colors: colors);
                        }
                        return _DrawerProfileHeaderSkeleton(colors: colors);
                      }

                      final location = [
                        user.city,
                        user.state,
                        user.country,
                      ]
                          .where(
                            (s) =>
                                s.trim().isNotEmpty &&
                                s.toLowerCase() != 'nill',
                          )
                          .join(', ');

                      return _DrawerProfileHeader(
                        colors: colors,
                        user: user,
                        location: location,
                        hasValidPhoto: _hasValidPhoto(user.photoURL),
                        hasValidCover: _hasValidCover(user.coverImageUrl),
                        coverImageUrl: user.coverImageUrl,
                        photoUrl: user.photoURL,
                        onTap: () {
                          Get.back();
                          Get.to(
                            () => ProfileScreen(currUser: user),
                          );
                        },
                      );
                    }),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: colors.promoSurface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: colors.border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: colors.promoIconSurface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.auto_awesome_mosaic_outlined,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Create your space',
                                        style: AppTextStyles.bodyBold(
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Share ideas, connect and grow together.',
                                        style: AppTextStyles.helper(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          Get.back();
                                          nav.selectedIndex.value = 2;
                                        },
                                        style: AppButtonStyles.pillOutline(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          minimumSize: const Size(0, 36),
                                        ),
                                        icon: const Icon(Icons.add, size: 14),
                                        label: const Text('Create Post'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          _DrawerTile(
                            colors: colors,
                            icon: Icons.bookmark_border_outlined,
                            label: 'Saved posts',
                            onTap: () =>
                                _showComingSoon(context, 'Saved posts'),
                          ),
                          _DrawerTile(
                            colors: colors,
                            icon: Icons.group_outlined,
                            label: 'Groups',
                            onTap: () => _showComingSoon(context, 'Groups'),
                          ),
                          _DrawerTile(
                            colors: colors,
                            icon: Icons.group_add_outlined,
                            label: 'Create Groups',
                            onTap: () =>
                                _showComingSoon(context, 'Create Groups'),
                          ),
                          _DrawerTile(
                            colors: colors,
                            icon: Icons.people_alt_outlined,
                            label: 'Community',
                            onTap: () => _showComingSoon(context, 'Community'),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(color: colors.border, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                children: [
                  _DrawerTile(
                    colors: colors,
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () => _showComingSoon(context, 'Settings'),
                  ),
                  _DrawerTile(
                    colors: colors,
                    icon: Icons.logout_outlined,
                    label: 'Log out',
                    isDestructive: true,
                    onTap: () {
                      Get.back();
                      nav.logout();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Shimmer placeholder matching the drawer profile header layout.
class _DrawerProfileHeaderSkeleton extends StatelessWidget {
  const _DrawerProfileHeaderSkeleton({required this.colors});

  final DrawerThemeColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppShimmer(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const ShimmerBone(
                  width: double.infinity, height: 108, borderRadius: 0),
              Positioned(
                left: 20,
                bottom: -30,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 3),
                  ),
                  child: const ShimmerBone(
                    width: 64,
                    height: 64,
                    borderRadius: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 38),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: AppShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBone(width: 160, height: 18, borderRadius: 6),
                SizedBox(height: 8),
                ShimmerBone(width: 220, height: 12, borderRadius: 6),
                SizedBox(height: 6),
                ShimmerBone(width: 140, height: 12, borderRadius: 6),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DrawerProfileHeader extends StatelessWidget {
  const _DrawerProfileHeader({
    required this.colors,
    required this.user,
    required this.location,
    required this.hasValidPhoto,
    required this.hasValidCover,
    required this.coverImageUrl,
    required this.photoUrl,
    required this.onTap,
  });

  final DrawerThemeColors colors;
  final UserApp? user;
  final String location;
  final bool hasValidPhoto;
  final bool hasValidCover;
  final String coverImageUrl;
  final String photoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 108,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: hasValidCover
                          ? cachedNetworkImageProvider(coverImageUrl)!
                          : const AssetImage(
                              'assets/images/auth/origin_bg.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Container(
                  height: 108,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.transparent,
                        AppColors.black.withValues(alpha: 0.28),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  bottom: -30,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.surface, width: 3),
                    ),
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: colors.promoSurface,
                      backgroundImage: hasValidPhoto
                          ? cachedNetworkImageProvider(photoUrl)
                          : null,
                      child: !hasValidPhoto
                          ? Text(
                              user?.name.isNotEmpty == true
                                  ? user!.name[0].toUpperCase()
                                  : 'U',
                              style: AppTextStyles.titleLarge(color: primary),
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 38),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name ?? '',
                    style: AppTextStyles.titleMedium(color: colors.textPrimary),
                  ),
                  if (user?.headline.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      user!.headline,
                      style: AppTextStyles.helper(color: colors.textSecondary),
                    ),
                  ],
                  if (location.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            location,
                            style: AppTextStyles.helper(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.colors,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final DrawerThemeColors colors;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final destructiveColor = Theme.of(context).colorScheme.error;
    final iconColor = isDestructive ? destructiveColor : colors.textPrimary;
    final labelColor = isDestructive ? destructiveColor : colors.textPrimary;

    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            icon,
            size: 22,
            color: iconColor,
          ),
          title: Text(
            label,
            style: (Theme.of(context).textTheme.bodyMedium ??
                    AppTextStyles.body(color: labelColor))
                .copyWith(
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            size: 20,
            color: colors.textSecondary,
          ),
          onTap: onTap,
        ),
        Divider(color: colors.border, height: 1),
      ],
    );
  }
}
