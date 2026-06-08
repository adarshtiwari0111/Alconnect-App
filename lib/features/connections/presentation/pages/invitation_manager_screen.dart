import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/app_snackbar.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:alconnect/features/connections/presentation/widgets/invitation_list_tile.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full-screen invitation manager with Received and Sent tabs.
class InvitationManagerScreen extends StatefulWidget {
  const InvitationManagerScreen({
    super.key,
    this.initialTab = 0,
  });

  /// 0 = Received, 1 = Sent
  final int initialTab;

  @override
  State<InvitationManagerScreen> createState() =>
      _InvitationManagerScreenState();
}

class _InvitationManagerScreenState extends State<InvitationManagerScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ConnectionController _controller = Get.find<ConnectionController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _controller.ensureRequestsLoaded();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        title: Text(
          'Invitation Manager',
          style: AppTextStyles.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () {},
            icon: Icon(Icons.settings_outlined, color: AppColors.textSecondary),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: AppTextStyles.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: AppTextStyles.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Received'),
            Tab(text: 'Sent'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ReceivedRequestsTab(controller: _controller),
          _SentRequestsTab(controller: _controller),
        ],
      ),
    );
  }
}

class _ReceivedRequestsTab extends StatelessWidget {
  const _ReceivedRequestsTab({required this.controller});

  final ConnectionController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final requests = controller.conRequests;
      final isLoading = controller.isLoadingRequests.value;

      if (isLoading && requests.isEmpty) {
        return FeedSkeletons.listTiles();
      }

      if (requests.isEmpty) {
        return const _EmptyInvitations(
          message: 'No invitations right now',
          subtitle: 'When someone invites you to connect, it will show up here.',
        );
      }

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => controller.fetchRequests(forceRefresh: true),
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _FilterChip(
                label: 'All (${requests.length})',
                isSelected: true,
              ),
            ),
            ...requests.asMap().entries.map((entry) {
              final request = entry.value;
              final isLast = entry.key == requests.length - 1;
              return InvitationListTile.fromReceivedRequest(
                request,
                isUpdating:
                    controller.updatingRequestIds.contains(request.id),
                onAccept: () => _handleAccept(controller, request),
                onDecline: () => _handleDecline(controller, request),
                showDivider: !isLast,
              );
            }),
          ],
        ),
      );
    });
  }
}

class _SentRequestsTab extends StatelessWidget {
  const _SentRequestsTab({required this.controller});

  final ConnectionController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final requests = controller.sentRequests;
      final isLoading = controller.isLoadingRequests.value;

      if (isLoading && requests.isEmpty) {
        return FeedSkeletons.listTiles();
      }

      if (requests.isEmpty) {
        return const _EmptyInvitations(
          message: 'No sent invitations',
          subtitle: 'Connection requests you send will appear here.',
        );
      }

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => controller.fetchSentRequests(forceRefresh: true),
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _FilterChip(
                label: 'People (${requests.length})',
                isSelected: true,
              ),
            ),
            ...requests.asMap().entries.map((entry) {
              final request = entry.value;
              final isLast = entry.key == requests.length - 1;
              return InvitationListTile.fromSentRequest(
                request,
                isUpdating:
                    controller.updatingRequestIds.contains(request.id),
                onWithdraw: () => _handleWithdraw(controller, request),
                showDivider: !isLast,
              );
            }),
          ],
        ),
      );
    });
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
  });

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.textTheme.bodySmall?.copyWith(
          color: isSelected ? AppColors.white : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyInvitations extends StatelessWidget {
  const _EmptyInvitations({
    required this.message,
    required this.subtitle,
  });

  final String message;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.mail_outline_rounded,
              size: 56,
              color: AppColors.textSecondary.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _handleAccept(
  ConnectionController controller,
  ConnectionRequestModel request,
) async {
  final ok = await controller.respondToRequest(request.id, 'accept');
  if (ok) {
    AppSnackbar.success('Connection accepted!');
  } else {
    AppSnackbar.error(
      controller.lastErrorMessage.value ?? 'Failed to accept',
    );
  }
}

Future<void> _handleDecline(
  ConnectionController controller,
  ConnectionRequestModel request,
) async {
  final ok = await controller.respondToRequest(request.id, 'reject');
  if (ok) {
    AppSnackbar.info('Request declined');
  } else {
    AppSnackbar.error(
      controller.lastErrorMessage.value ?? 'Failed to decline',
    );
  }
}

Future<void> _handleWithdraw(
  ConnectionController controller,
  ConnectionRequestModel request,
) async {
  final ok = await controller.withdrawRequest(request.id);
  if (ok) {
    AppSnackbar.info('Request withdrawn');
  } else {
    AppSnackbar.error(
      controller.lastErrorMessage.value ?? 'Failed to withdraw',
    );
  }
}

/// Navigate to the invitation manager screen.
void openInvitationManager({int initialTab = 0}) {
  Get.toNamed(
    AppRoutes.invitationManager,
    arguments: {'initialTab': initialTab},
  );
}
