import 'package:flutter/material.dart';
import 'package:alconnect/app/theme/app_colors.dart';

class PostReactionPicker extends StatelessWidget {
  const PostReactionPicker({
    super.key,
    required this.selectedReaction,
    required this.onReactionSelected,
    required this.likeCount,
    required this.clapCount,
    required this.loveCount,
    this.iconGap = 8,
  });

  final String? selectedReaction;
  final ValueChanged<String> onReactionSelected;
  final int likeCount;
  final int clapCount;
  final int loveCount;
  final double iconGap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ReactionPickerItem(
          reactionType: 'like',
          image: 'thumbs_up.png',
          count: likeCount,
          backgroundColor: AppColors.reactionLike,
          isSelected: selectedReaction == 'like',
          onTap: onReactionSelected,
        ),
        SizedBox(width: iconGap),
        _ReactionPickerItem(
          reactionType: 'clap',
          image: 'insightful.png',
          count: clapCount,
          backgroundColor: AppColors.reactionInsightful,
          isSelected: selectedReaction == 'clap',
          onTap: onReactionSelected,
        ),
        SizedBox(width: iconGap),
        _ReactionPickerItem(
          reactionType: 'love',
          image: 'love.png',
          count: loveCount,
          backgroundColor: AppColors.reactionLove,
          isSelected: selectedReaction == 'love',
          onTap: onReactionSelected,
        ),
      ],
    );
  }
}

class _ReactionPickerItem extends StatelessWidget {
  const _ReactionPickerItem({
    required this.reactionType,
    required this.image,
    required this.count,
    required this.backgroundColor,
    required this.isSelected,
    required this.onTap,
  });

  final String reactionType;
  final String image;
  final int count;
  final Color backgroundColor;
  final bool isSelected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(reactionType),
      child: SizedBox(
        width: 42,
        height: 48,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 130),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Image.asset(
                'assets/images/$image',
                width: 24,
                height: 24,
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}