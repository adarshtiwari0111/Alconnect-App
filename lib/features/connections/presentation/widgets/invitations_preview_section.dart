import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/app_snackbar.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:alconnect/features/connections/presentation/pages/invitation_manager_screen.dart';
import 'package:alconnect/features/connections/presentation/widgets/invitation_list_tile.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Compact LinkedIn-style invitations preview for Explore / People tab.
class InvitationsPreviewSection extends StatelessWidget {
  const InvitationsPreviewSection({
    super.key,
    required this.controller,
    this.previewLimit = 3,
  });

  final ConnectionController controller;
  final int previewLimit;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final received = controller.conRequests;
      final sent = controller.sentRequests;
      final isLoading = controller.isLoadingRequests.value;
      final totalCount = received.length + sent.length;

      if (isLoading && totalCount == 0) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: List.generate(
              2,
              (_) => const ListTileSkeleton(),
            ),
          ),
        );
      }

      if (totalCount == 0) return const SizedBox.shrink();

      final receivedPreview = received.take(previewLimit).toList();
      final sentPreview = sent.take(previewLimit).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => openInvitationManager(initialTab: 0),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Invitations ($totalCount)',
                      style: AppTextStyles.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (received.isNotEmpty) ...[
            _SubsectionHeader(
              title: 'Received (${received.length})',
              onTap: () => openInvitationManager(initialTab: 0),
            ),
            ...receivedPreview.asMap().entries.map((entry) {
              final request = entry.value;
              final hasMoreBelow = entry.key < receivedPreview.length - 1 ||
                  sent.isNotEmpty ||
                  received.length > previewLimit;
              return InvitationListTile.fromReceivedRequest(
                request,
                compact: true,
                isUpdating:
                    controller.updatingRequestIds.contains(request.id),
                onAccept: () => _handleAccept(controller, request),
                onDecline: () => _handleDecline(controller, request),
                showDivider: hasMoreBelow,
              );
            }),
            if (received.length > previewLimit)
              _ShowAllLink(
                label: 'Show all ${received.length} received',
                onTap: () => openInvitationManager(initialTab: 0),
              ),
          ],
          if (sent.isNotEmpty) ...[
            _SubsectionHeader(
              title: 'Sent (${sent.length})',
              onTap: () => openInvitationManager(initialTab: 1),
            ),
            ...sentPreview.asMap().entries.map((entry) {
              final request = entry.value;
              final hasMoreBelow = entry.key < sentPreview.length - 1 ||
                  sent.length > previewLimit;
              return InvitationListTile.fromSentRequest(
                request,
                isUpdating:
                    controller.updatingRequestIds.contains(request.id),
                onWithdraw: () => _handleWithdraw(controller, request),
                showDivider: hasMoreBelow,
              );
            }),
            if (sent.length > previewLimit)
              _ShowAllLink(
                label: 'Show all ${sent.length} sent',
                onTap: () => openInvitationManager(initialTab: 1),
              ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Divider(color: AppColors.border),
          ),
        ],
      );
    });
  }
}

class _SubsectionHeader extends StatelessWidget {
  const _SubsectionHeader({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text(
          title,
          style: AppTextStyles.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _ShowAllLink extends StatelessWidget {
  const _ShowAllLink({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          label,
          style: AppTextStyles.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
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
    AppSnackbar.error(controller.lastErrorMessage.value ?? 'Failed to accept');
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
