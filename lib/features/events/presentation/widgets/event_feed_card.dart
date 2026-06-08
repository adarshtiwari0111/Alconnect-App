import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/models/event/event_category_model.dart';
import 'package:alconnect/models/event/event_model.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class EventFeedCard extends StatelessWidget {
  const EventFeedCard({
    super.key,
    required this.event,
    required this.onTap,
    this.isRegistered = false,
    this.isOwner = false,
    this.onRegister,
    this.onEdit,
  });

  final EventModel      event;
  final VoidCallback    onTap;
  final bool            isRegistered;
  final bool            isOwner;
  final VoidCallback?   onRegister;
  final VoidCallback?   onEdit;

  @override
  Widget build(BuildContext context) {
    final cat = event.primaryCategory;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 14),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: event.isFeatured
                ? AppColors.primary
                : AppColors.border,
            width: event.isFeatured ? 1.5 : 1,
          ),
        ),
        color: AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Banner ──────────────────────────────────────
            Stack(
              children: [
                // Image
                event.bannerUrl != null && event.bannerUrl!.isNotEmpty
                    ? AppCachedImage(
                        imageUrl: event.bannerUrl,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            _bannerPlaceholder(cat),
                      )
                    : _bannerPlaceholder(cat),

                // Gradient overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                ),

                // Category chip (top left)
                if (cat != null)
                  Positioned(
                    top: 10, left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: cat.flutterColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(cat.iconData, size: 11,
                              color: Colors.white),
                          const SizedBox(width: 4),
                          Text(cat.name,
                            style: AppTextStyles.style(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            )),
                        ],
                      ),
                    ),
                  ),

                // Featured badge
                if (event.isFeatured)
                  Positioned(
                    top: 10, right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Featured',
                        style: AppTextStyles.style(
                          fontSize: 10, fontWeight: FontWeight.w700,
                          color: Colors.white,
                        )),
                    ),
                  ),

                // Prize pool (bottom left)
                if (event.hasPrize)
                  Positioned(
                    bottom: 10, left: 10,
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events_rounded,
                            color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text('₹${event.prizePool} Prize Pool',
                          style: AppTextStyles.style(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: Colors.white,
                          )),
                      ],
                    ),
                  ),

                // Owner badge
                if (isOwner)
                  Positioned(
                    bottom: 10, right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 10, color: AppColors.primary),
                          const SizedBox(width: 3),
                          Text('Your Event',
                            style: AppTextStyles.style(
                              fontSize: 10, fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            )),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            // ── Body ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + pending badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(event.title,
                          style: AppTextStyles.style(
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      ),
                      if (event.isPending)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Pending',
                            style: AppTextStyles.style(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: Colors.orange,
                            )),
                        ),
                      if (onEdit != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          onPressed: onEdit,
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          tooltip: 'Edit event',
                        ),
                    ],
                  ),

                  // Short desc
                  if (event.shortDescription.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(event.shortDescription,
                      style: AppTextStyles.style(
                          fontSize: 13, color: AppColors.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  ],

                  const SizedBox(height: 10),

                  // Date + Location row
                  Row(
                    children: [
                      const Icon(Iconsax.calendar,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM d, yyyy • h:mm a')
                            .format(event.eventDate),
                        style: AppTextStyles.style(
                          fontSize: 12, fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        )),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        event.isOnline
                            ? Icons.videocam_outlined
                            : Iconsax.location,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(event.locationDisplay,
                          style: AppTextStyles.style(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),

                  // Highlights chips
                  if (event.highlights.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6, runSpacing: 6,
                      children: event.highlights.take(4).map((h) =>
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(h,
                            style: AppTextStyles.style(
                              fontSize: 11, fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            )),
                        ),
                      ).toList(),
                    ),
                  ],

                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),

                  // Stats row + Register button
                  Row(
                    children: [
                      // Registrations
                      Icon(Iconsax.people, size: 14,
                          color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        event.registrationLimit > 0
                            ? '${event.registrationCount}/'
                              '${event.registrationLimit}'
                            : '${event.registrationCount} registered',
                        style: AppTextStyles.style(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                      if (event.isFull) ...[
                        const SizedBox(width: 6),
                        Text('Full',
                          style: AppTextStyles.style(
                            fontSize: 11, fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          )),
                      ],
                      const Spacer(),
                      // Register CTA
                      if (!isOwner)
                        SizedBox(
                          height: 34,
                          child: ElevatedButton(
                            onPressed: (isRegistered ||
                                    event.isFull ||
                                    !event.isRegistrationOpen)
                                ? null
                                : onRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isRegistered
                                  ? AppColors.success
                                  : AppColors.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  AppColors.surfaceMuted,
                              shape: const StadiumBorder(),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16),
                              textStyle: AppTextStyles.style(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isRegistered)
                                  const Icon(Icons.check_rounded,
                                      size: 14),
                                if (isRegistered)
                                  const SizedBox(width: 4),
                                Text(isRegistered
                                    ? 'Registered'
                                    : event.isFull
                                        ? 'Full'
                                        : 'Register'),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bannerPlaceholder(EventCategory? cat) {
    return Container(
      height: 160,
      width: double.infinity,
      color: cat?.flutterColor.withValues(alpha: 0.15) ??
          AppColors.primarySurface,
      child: Center(
        child: Icon(
          cat?.iconData ?? Icons.event_rounded,
          size: 48,
          color: cat?.flutterColor.withValues(alpha: 0.5) ??
              AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
