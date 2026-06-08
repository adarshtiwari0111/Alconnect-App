import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class OwnMessageCard extends StatelessWidget {
  const OwnMessageCard(this.message, this.time, {super.key, this.isSeen = false});
  final String message;
  final String time;
  final bool isSeen;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth * 0.78,
          minWidth: 120,
        ),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          color: AppColors.chatSentBubble,
          margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 62,
                  top: 5,
                  bottom: 20,
                ),
                child: Text(
                  message,
                  style: AppTextStyles.textTheme.bodyLarge?.copyWith(
                    color: AppColors.black87,
                  ),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 10,
                child: Row(
                  children: [
                    Text(
                      time,
                      style: AppTextStyles.postMeta.copyWith(
                        fontSize: 13,
                        color: AppColors.black54,
                      ),
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    Icon(
                      Icons.done_all,
                      size: 20,
                      color: isSeen
                          ? AppColors.info
                          : AppColors.textSecondary.withValues(alpha: 0.75),
                    ),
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
