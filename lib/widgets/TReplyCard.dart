import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class ReplyCard extends StatelessWidget {
  const ReplyCard(this.message, this.time, {super.key});
  final String message;
  final String time;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth * 0.78,
          minWidth: 104,
        ),
        child: Card(
          elevation: 1,
          color: AppColors.chatReceivedBubble,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(
              color: AppColors.chatReceivedBubbleAccent,
              width: 0.8,
            ),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 8,
                  right: 56,
                  top: 5,
                  bottom: 18,
                ),
                child: Text(
                  message,
                  style: AppTextStyles.textTheme.bodyLarge?.copyWith(
                    color: AppColors.lightTextPrimary,
                  ),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 10,
                child: Text(
                  time,
                  style: AppTextStyles.postMeta.copyWith(
                    fontSize: 13,
                    color: AppColors.chatReceivedMeta,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
