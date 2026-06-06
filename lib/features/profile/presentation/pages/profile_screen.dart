import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/connections/data/services/connection_services.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/features/connections/presentation/pages/connections_list_screen.dart';
import 'package:alconnect/features/profile/presentation/providers/profile_provider.dart';
import 'package:alconnect/features/profile/presentation/widgets/mobile_verification_card.dart';
import 'package:alconnect/features/profile/presentation/widgets/profile_ui.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.currUser});

  final UserApp? currUser;

  Future<void> _showPhotoSourcePicker(BuildContext context) async {
    final provider = context.read<ProfileProvider>();
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.pop(context, 'gallery'),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () => Navigator.pop(context, 'camera'),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: AppColors.error),
                title: const Text('Remove Photo'),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
            ],
          ),
        );
      },
    );

    if (selected == 'gallery') {
      await provider.changeProfilePhoto(ImageSource.gallery);
    } else if (selected == 'camera') {
      await provider.changeProfilePhoto(ImageSource.camera);
    } else if (selected == 'remove') {
      await provider.removeProfilePhoto();
    }
  }

  Future<void> _showCoverSourcePicker(BuildContext context) async {
    final provider = context.read<ProfileProvider>();
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose cover from gallery'),
                onTap: () => Navigator.pop(context, 'gallery'),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a cover photo'),
                onTap: () => Navigator.pop(context, 'camera'),
              ),
              if (provider.hasValidCoverUrl(provider.coverUrl))
                ListTile(
                  leading: Icon(Icons.delete_outline, color: AppColors.error),
                  title: const Text('Remove cover photo'),
                  onTap: () => Navigator.pop(context, 'remove'),
                ),
            ],
          ),
        );
      },
    );

    if (selected == 'gallery') {
      await provider.changeCoverPhoto(ImageSource.gallery);
    } else if (selected == 'camera') {
      await provider.changeCoverPhoto(ImageSource.camera);
    } else if (selected == 'remove') {
      await provider.removeCoverPhoto();
    }
  }

  Future<void> _showOwnMenu(
      BuildContext context, ProfileProvider provider) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () => Navigator.pop(context, 'logout'),
            ),
          ],
        ),
      ),
    );
    if (selected == 'logout') {
      await provider.onMenuSelected('logout');
    }
  }

  Future<void> _confirmDisconnect(
    BuildContext context,
    ProfileProvider provider,
  ) async {
    final name = provider.currentUser?.name.trim();
    final displayName =
        name != null && name.isNotEmpty ? name : 'this user';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove connection?'),
        content: Text(
          'You will no longer be connected with $displayName.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Disconnect',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.disconnectConnection();
    }
  }

  String? _aboutText(UserApp? user) {
    if (user == null) return null;
    final bioCandidates = [
      if (_hasText(user.headline)) user.headline,
      [
        if (_hasText(user.designation)) user.designation,
        if (_hasText(user.company)) 'at ${user.company}',
      ].join(' '),
    ].where((s) => s.trim().isNotEmpty).toList();
    if (bioCandidates.isEmpty) return null;
    return bioCandidates.first;
  }

  bool _hasText(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    return trimmed.isNotEmpty && trimmed.toLowerCase() != 'nill';
  }

  @override
  Widget build(BuildContext context) {
    final theme = ProfileTheme.of(context);
    final navigationController = Get.find<NavigationController>();

    Widget profileForUser(UserApp? resolvedUser) {
      return ChangeNotifierProvider(
        key: ValueKey(resolvedUser?.id ?? 'own-profile'),
        create: (_) {
          final provider = ProfileProvider(
            user: resolvedUser,
            imagePicker: ImagePicker(),
            uploadService: GlobalUploadService(),
            connectionServices: Get.find<ConnectionServices>(),
            postController: Get.find<PostController>(),
            authServices: Get.find<AuthServices>(),
            navigationController: Get.find<NavigationController>(),
          );

          // Avoid triggering GetX `Obx` updates during widget build.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            provider.initialize();
          });

          return provider;
        },
        child: Consumer<ProfileProvider>(
          builder: (context, provider, _) {
            final user = provider.currentUser;
            final showSkeleton = !provider.isOwnProfile &&
                provider.isLoadingOtherProfile;

            if (showSkeleton) {
              return ProfilePageSkeleton(theme: theme, showBackAppBar: true);
            }
          final experiences = (user?.resolvedExperiences ?? const [])
              .where((e) => e.hasContent)
              .toList();
          final educations = (user?.resolvedEducations ?? const [])
              .where((e) => e.hasContent)
              .toList();
          final about = _aboutText(user);
          final posts = provider.selfPosts;

          return Scaffold(
            backgroundColor: theme.surfaceMuted,
            extendBodyBehindAppBar: !provider.isOwnProfile,
            appBar: provider.isOwnProfile
                ? null
                : AppBar(
                    backgroundColor: AppColors.transparent,
                    elevation: 0,
                    foregroundColor: AppColors.white,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 20),
                      onPressed: () => Get.back(),
                    ),
                  ),
            body: SafeArea(
              top: provider.isOwnProfile,
              bottom: false,
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  await Future.wait([
                    provider.loadSelfPosts(),
                    provider.loadConnections(),
                    if (!provider.isOwnProfile) provider.loadOtherUserProfile(),
                  ]);
                },
                child: ListView(
                  padding: const EdgeInsets.only(top: 0, bottom: 24),
                  children: [
                  ProfileHeaderCard(
                    theme: theme,
                    user: user,
                    photoUrl: provider.photoUrl,
                    coverImageUrl: provider.coverUrl,
                    hasValidPhoto:
                        provider.hasValidPhotoUrl(provider.photoUrl),
                    hasValidCover:
                        provider.hasValidCoverUrl(provider.coverUrl),
                    isCoverShimmer: !provider.isOwnProfile &&
                        provider.isLoadingOtherProfile &&
                        !provider.hasValidCoverUrl(provider.coverUrl),
                    isOwnProfile: provider.isOwnProfile,
                    isUpdatingPhoto: provider.isUpdatingPhoto,
                    isUpdatingCover: provider.isUpdatingCover,
                    onPhotoTap: () => _showPhotoSourcePicker(context),
                    onCoverTap: () => _showCoverSourcePicker(context),
                    onEditProfile: provider.handlePrimaryAction,
                    onMore: provider.isOwnProfile
                        ? () => _showOwnMenu(context, provider)
                        : null,
                    onConnect: provider.handlePrimaryAction,
                    isConnectLoading: provider.isSendingRequest ||
                        (!provider.isOwnProfile &&
                            provider.isLoadingOtherProfile),
                    connectLabel: provider.primaryActionLabel(),
                    canConnect: provider.connectionStatus ==
                            ConnectionStatus.none ||
                        provider.connectionStatus == ConnectionStatus.self,
                    isConnected: provider.isConnected,
                    onDisconnect: () => _confirmDisconnect(context, provider),
                    isDisconnectLoading: provider.isDisconnecting,
                    isPendingSent: provider.isPendingSent,
                    onWithdraw: provider.withdrawPendingRequest,
                    isWithdrawLoading: provider.isWithdrawingRequest,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileConnectionsStatCard(
                            theme: theme,
                            count: provider.connectionsCount,
                            isLoading: provider.isLoadingNetwork,
                            onTap: provider.isOwnProfile
                                ? () {
                                    Get.to(
                                      () => ConnectionsListScreen(
                                        connections:
                                            provider.connections.toList(),
                                        onRefresh: () async {
                                          await provider.loadConnections();
                                          return provider.connections.toList();
                                        },
                                      ),
                                    );
                                  }
                                : null,
                          ),
                          const SizedBox(width: 10),
                          ProfileEducationStatCard(theme: theme, user: user),
                        ],
                      ),
                    ),
                  ),
                  if (provider.isOwnProfile && user != null)
                    MobileVerificationCard(
                      theme: theme,
                      user: user,
                      onVerified: () async {
                        await provider.navigationController.getUser();
                        final refreshed =
                            provider.navigationController.currentUser.value;
                        if (refreshed != null) {
                          provider.applyUser(refreshed);
                        }
                      },
                    ),
                  if (about != null)
                    ProfileAboutCard(
                      theme: theme,
                      text: about,
                      onEdit: provider.isOwnProfile
                          ? provider.handlePrimaryAction
                          : null,
                    ),
                  if (user != null)
                    ProfileSurfaceCard(
                      theme: theme,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProfileSectionHeader(
                            theme: theme,
                            title: provider.isOwnProfile ? 'My Posts' : 'Posts',
                            trailing: posts.isNotEmpty
                                ? ProfileViewAllLink(
                                    label: 'See all posts',
                                    onTap: () => Get.toNamed(
                                      AppRoutes.userPosts,
                                      arguments: {
                                        'userId': user.id,
                                        'userName': user.name.isNotEmpty
                                            ? user.name
                                            : 'User',
                                        'isOwnProfile':
                                            provider.isOwnProfile,
                                      },
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          if (posts.isEmpty)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              child: Column(
                                children: [
                                  const Icon(Icons.post_add_outlined,
                                      size: 36,
                                      color: AppColors.primaryLight),
                                  const SizedBox(height: 8),
                                  Text(
                                    provider.isOwnProfile
                                        ? 'Share your first post with the network.'
                                        : 'No posts to show yet.',
                                    style: AppTextStyles.body(
                                        color: theme.textSecondary),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (provider.isOwnProfile) ...[
                                    const SizedBox(height: 12),
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        Get.find<NavigationController>()
                                            .selectedIndex
                                            .value = 2;
                                        if (Navigator.canPop(context)) {
                                          Navigator.pop(context);
                                        }
                                      },
                                      icon: const Icon(Icons.add, size: 16),
                                      label: const Text('Create a post'),
                                      style: AppButtonStyles.pillOutline(),
                                    ),
                                  ],
                                ],
                              ),
                            )
                          else
                            ProfileActivityPreview(
                              theme: theme,
                              post: posts.first,
                              userName:
                                  user.name.isNotEmpty ? user.name : 'User',
                              userPhoto: provider.photoUrl,
                              subtitle: _hasText(user.headline)
                                  ? user.headline
                                  : null,
                              showAlumniBadge: _hasText(user.role),
                            ),
                        ],
                      ),
                    ),
                  if (experiences.isNotEmpty)
                    ProfileSurfaceCard(
                      theme: theme,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProfileSectionHeader(
                            theme: theme,
                            title: 'Current Journey',
                            onAdd: provider.isOwnProfile
                                ? provider.handlePrimaryAction
                                : null,
                            onEdit: provider.isOwnProfile
                                ? provider.handlePrimaryAction
                                : null,
                          ),
                          const SizedBox(height: 8),
                          ...experiences.take(3).map(
                                (item) => ProfileJourneyTile(
                                  theme: theme,
                                  leadingLabel: item.company.isNotEmpty
                                      ? item.company[0].toUpperCase()
                                      : '?',
                                  dateLine: experienceDateLine(item),
                                  title: item.title.isNotEmpty
                                      ? item.title
                                      : 'Experience',
                                  subtitle: item.company,
                                  subtitleBold: true,
                                  description: item.location,
                                ),
                              ),
                          if (experiences.length > 3)
                            ProfileViewAllLink(
                              label: 'View Full Journey',
                              onTap: provider.isOwnProfile
                                  ? provider.handlePrimaryAction
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  if (educations.isNotEmpty)
                    ProfileSurfaceCard(
                      theme: theme,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProfileSectionHeader(
                            theme: theme,
                            title: 'Educational Journey',
                            onAdd: provider.isOwnProfile
                                ? provider.handlePrimaryAction
                                : null,
                            onEdit: provider.isOwnProfile
                                ? provider.handlePrimaryAction
                                : null,
                          ),
                          const SizedBox(height: 8),
                          ...educations.take(3).map(
                                (item) => ProfileJourneyTile(
                                  theme: theme,
                                  leadingLabel: item.school.isNotEmpty
                                      ? item.school[0].toUpperCase()
                                      : 'E',
                                  leadingIsCircle: true,
                                  dateLine: educationDateLine(item),
                                  title: item.school.isNotEmpty
                                      ? item.school
                                      : 'Education',
                                  subtitle: _joinDegree(item),
                                  description: educationBatchLabel(item)
                                          .isNotEmpty
                                      ? educationBatchLabel(item)
                                      : null,
                                ),
                              ),
                          if (educations.length > 3)
                            ProfileViewAllLink(
                              label: 'View Full Education',
                              onTap: provider.isOwnProfile
                                  ? provider.handlePrimaryAction
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  if (provider.isOwnProfile)
                    ProfileClubsCard(
                      theme: theme,
                      clubs: const [],
                      onAdd: provider.handlePrimaryAction,
                      onEdit: provider.handlePrimaryAction,
                    ),
                  if (provider.isOwnProfile)
                    ProfileAchievementsCard(
                      theme: theme,
                      achievements: const [],
                      onAdd: provider.handlePrimaryAction,
                      onEdit: provider.handlePrimaryAction,
                    ),
                  if (user != null && user.skillsList.isNotEmpty)
                    ProfileSurfaceCard(
                      theme: theme,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProfileSectionHeader(
                            theme: theme,
                            title: 'Skills',
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: user.skillsList
                                .map((skill) => ProfileBadgeChip(label: skill))
                                .toList(),
                          ),
                        ],
                      ),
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

    if (currUser != null) {
      return profileForUser(currUser);
    }

    return Obx(() => profileForUser(navigationController.currentUser.value));
  }

  String _joinDegree(ProfileEducation item) {
    return [
      if (item.degree.trim().isNotEmpty) item.degree,
      if (item.fieldOfStudy.trim().isNotEmpty) item.fieldOfStudy,
    ].join(' • ');
  }
}
