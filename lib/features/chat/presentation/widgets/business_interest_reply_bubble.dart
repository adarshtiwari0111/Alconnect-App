import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/chat/utils/business_interest_reply_message.dart';
import 'package:flutter/material.dart';

/// WhatsApp-style bubble for a reply to someone's business interest.
class BusinessInterestReplyBubble extends StatelessWidget {
  const BusinessInterestReplyBubble({
    super.key,
    required this.payload,
    required this.time,
    required this.isMe,
    this.isSeen = false,
    this.viewerUserId,
    this.otherUserName,
  });

  final BusinessInterestReplyPayload payload;
  final String time;
  final bool isMe;
  final bool isSeen;
  final String? viewerUserId;
  final String? otherUserName;

  String get _contextLabel {
    final business = payload.businessName.trim().isNotEmpty
        ? payload.businessName.trim()
        : 'your business';
    final fromName = payload.fromUserName.trim().isNotEmpty
        ? payload.fromUserName.trim()
        : 'Alumni';

    if (isMe) {
      return 'You replied to $fromName\'s interest';
    }
    if (payload.fromUserId == viewerUserId) {
      return '${otherUserName ?? 'They'} replied to your interest';
    }
    return 'Replied to interest in $business';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bubbleColor =
        isMe ? AppColors.chatSentBubble : AppColors.chatReceivedBubble;
    final quoteBg = isMe
        ? AppColors.primarySurface.withValues(alpha: 0.55)
        : AppColors.surfaceMuted;
    final quoteAccent =
        isMe ? AppColors.primary : AppColors.chatReceivedBubbleAccent;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth * 0.82,
          minWidth: 160,
        ),
        child: Card(
          elevation: 1,
          color: bubbleColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isMe
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : AppColors.chatReceivedBubbleAccent,
              width: 0.8,
            ),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _contextLabel,
                  style: AppTextStyles.helper(
                    color: isMe
                        ? AppColors.chipPurpleText
                        : AppColors.textSecondary,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: quoteBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border(
                      left: BorderSide(color: quoteAccent, width: 3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (payload.interestType.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.chipPurpleBg,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            payload.interestType,
                            style: AppTextStyles.style(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.chipPurpleText,
                            ),
                          ),
                        ),
                      if (payload.businessName.isNotEmpty)
                        Text(
                          payload.businessName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyBold().copyWith(
                            fontSize: 13,
                          ),
                        ),
                      if (payload.interestMessage.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          payload.interestMessage,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body(
                            color: AppColors.textSecondary,
                          ).copyWith(fontSize: 13, height: 1.35),
                        ),
                      ],
                    ],
                  ),
                ),
                if (payload.hasReplyText) ...[
                  const SizedBox(height: 8),
                  Text(
                    payload.text,
                    style: AppTextStyles.body(
                      color: isMe
                          ? AppColors.textPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        time,
                        style: AppTextStyles.helper(
                          color: isMe
                              ? AppColors.black54
                              : AppColors.chatReceivedMeta,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.done_all,
                          size: 18,
                          color: isSeen
                              ? AppColors.info
                              : AppColors.textSecondary
                                  .withValues(alpha: 0.75),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
