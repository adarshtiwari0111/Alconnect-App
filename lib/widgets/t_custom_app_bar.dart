import 'package:alconnect/app/theme/app_colors.dart';
// import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/chat/presentation/controllers/chat_controller.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shared top app bar used across feed and network-style screens.
class TCustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const TCustomAppBar({
    super.key,
    this.onLeadingPressed,
    this.onActionPressed,
    required this.textEditingController,
    required this.currentUser,
  });

  final VoidCallback? onLeadingPressed;
  final VoidCallback? onActionPressed;
  final TextEditingController textEditingController;
  final UserApp? currentUser;

  @override
  State<TCustomAppBar> createState() => _TCustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(64);
}

class _TCustomAppBarState extends State<TCustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // ── Avatar ────────────────────────────────────────────────
              GestureDetector(
                onTap: widget.onLeadingPressed,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: widget.currentUser?.photoURL != null &&
                          widget.currentUser!.photoURL != "Nill"
                      ? AppCachedImage(
                          imageUrl: widget.currentUser!.photoURL,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Image.asset(
                            "assets/images/profile_1.jpeg",
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          "assets/images/profile_1.jpeg",
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(width: 8),

              // ── Search pill ───────────────────────────────────────────
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: TextFormField(
                    controller: widget.textEditingController,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    decoration: InputDecoration(
                      hintText: 'Try to search something...',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      isDense: true,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 0,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // ── Message icon ──────────────────────────────────────────
              _MessageIconButton(onTap: widget.onActionPressed),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageIconButton extends StatelessWidget {
  const _MessageIconButton({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ChatController>()
        ? Get.find<ChatController>()
        : null;

    Widget iconWithBadge(int unread) {
      return SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.textPrimary,
              size: 26,
            ),
            if (unread > 0)
              Positioned(
                top: 3,
                right: 2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.surface, width: 1.2),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : unread.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: controller == null
          ? iconWithBadge(0)
          : Obx(() => iconWithBadge(controller.unreadCount.value)),
    );
  }
}
