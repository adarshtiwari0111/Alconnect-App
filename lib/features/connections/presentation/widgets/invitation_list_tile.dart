import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/open_user_profile.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

enum InvitationTileMode { received, sent }

/// LinkedIn-style invitation row for received or sent requests.
class InvitationListTile extends StatelessWidget {
  const InvitationListTile.received({
    super.key,
    required this.userId,
    required this.name,
    required this.photoUrl,
    required this.headline,
    required this.isUpdating,
    required this.onAccept,
    required this.onDecline,
    this.showDivider = true,
    this.compact = false,
  })  : mode = InvitationTileMode.received,
        timestampLabel = null,
        onWithdraw = null;

  const InvitationListTile.sent({
    super.key,
    required this.userId,
    required this.name,
    required this.photoUrl,
    required this.headline,
    required this.timestampLabel,
    required this.isUpdating,
    required this.onWithdraw,
    this.showDivider = true,
  })  : mode = InvitationTileMode.sent,
        compact = false,
        onAccept = null,
        onDecline = null;

  final InvitationTileMode mode;
  final String userId;
  final String name;
  final String photoUrl;
  final String headline;
  final String? timestampLabel;
  final bool isUpdating;
  final bool showDivider;
  final bool compact;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onWithdraw;

  factory InvitationListTile.fromReceivedRequest(
    ConnectionRequestModel request, {
    required bool isUpdating,
    required VoidCallback onAccept,
    required VoidCallback onDecline,
    bool showDivider = true,
    bool compact = false,
  }) {
    return InvitationListTile.received(
      userId: request.senderId,
      name: request.senderName,
      photoUrl: request.senderPhotoUrl,
      headline: request.senderHeadline,
      isUpdating: isUpdating,
      onAccept: onAccept,
      onDecline: onDecline,
      showDivider: showDivider,
      compact: compact,
    );
  }

  factory InvitationListTile.fromSentRequest(
    ConnectionRequestModel request, {
    required bool isUpdating,
    required VoidCallback onWithdraw,
    bool showDivider = true,
  }) {
    return InvitationListTile.sent(
      userId: request.receiverId,
      name: request.receiverName,
      photoUrl: request.receiverPhotoUrl,
      headline: request.receiverHeadline,
      timestampLabel:
          'Sent ${timeago.format(request.createdAt, locale: 'en_short')} ago',
      isUpdating: isUpdating,
      onWithdraw: onWithdraw,
      showDivider: showDivider,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 10 : 14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => openUserProfile(
                    userId,
                    name: name,
                    photoUrl: photoUrl,
                    headline: headline,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Avatar(name: name, photoUrl: photoUrl),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (mode == InvitationTileMode.received)
                              _ReceivedMessage(name: name, compact: compact)
                            else
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    AppTextStyles.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            if (headline.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                headline,
                                maxLines: compact ? 1 : 2,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    AppTextStyles.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                            if (timestampLabel != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                timestampLabel!,
                                style:
                                    AppTextStyles.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _TrailingActions(
                mode: mode,
                isUpdating: isUpdating,
                onAccept: onAccept,
                onDecline: onDecline,
                onWithdraw: onWithdraw,
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.border,
            indent: 16,
            endIndent: 16,
          ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.photoUrl});

  final String name;
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 28,
      backgroundColor: AppColors.primarySurface,
      backgroundImage:
          photoUrl.isNotEmpty ? cachedNetworkImageProvider(photoUrl) : null,
      child: photoUrl.isEmpty
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            )
          : null,
    );
  }
}

class _ReceivedMessage extends StatelessWidget {
  const _ReceivedMessage({required this.name, required this.compact});

  final String name;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final baseStyle = AppTextStyles.textTheme.bodyMedium?.copyWith(
      color: AppColors.textPrimary,
      height: 1.35,
    );
    final boldStyle = baseStyle?.copyWith(fontWeight: FontWeight.w700);

    return RichText(
      maxLines: compact ? 2 : 3,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: name, style: boldStyle),
          const TextSpan(text: ' is inviting you to connect'),
        ],
      ),
    );
  }
}

class _TrailingActions extends StatelessWidget {
  const _TrailingActions({
    required this.mode,
    required this.isUpdating,
    this.onAccept,
    this.onDecline,
    this.onWithdraw,
  });

  final InvitationTileMode mode;
  final bool isUpdating;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    if (isUpdating) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (mode == InvitationTileMode.sent) {
      return TextButton(
        onPressed: onWithdraw,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          'Withdraw',
          style: AppTextStyles.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CircleActionButton(
          icon: Icons.close_rounded,
          iconColor: AppColors.textSecondary,
          borderColor: AppColors.border,
          backgroundColor: AppColors.surfaceMuted,
          onPressed: onDecline,
        ),
        const SizedBox(width: 8),
        _CircleActionButton(
          icon: Icons.check_rounded,
          iconColor: AppColors.primary,
          borderColor: AppColors.primary,
          backgroundColor: AppColors.surface,
          onPressed: onAccept,
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.backgroundColor,
    required this.onPressed,
  });

  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: CircleBorder(
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 22, color: iconColor),
        ),
      ),
    );
  }
}
