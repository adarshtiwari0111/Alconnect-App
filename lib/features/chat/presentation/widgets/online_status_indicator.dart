import 'package:alconnect/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Online status indicator widget shown in inbox list items
class OnlineStatusIndicator extends StatelessWidget {
  final bool isOnline;
  final double size;
  final EdgeInsetsGeometry? padding;

  const OnlineStatusIndicator({
    Key? key,
    required this.isOnline,
    this.size = 12.0,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.all(0),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isOnline ? AppColors.online : AppColors.grey,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.white,
            width: 2,
          ),
        ),
      ),
    );
  }
}
