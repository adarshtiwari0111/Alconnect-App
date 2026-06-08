import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/business/presentation/widgets/business_cover_image.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';

/// Alumni / student business card for the Explore → Business tab (Figma layout).
class BusinessFeedCard extends StatefulWidget {
  const BusinessFeedCard({
    super.key,
    required this.business,
    this.onViewDetails,
    this.onShowInterest,
    this.onEdit,
    this.isOwner = false,
    this.sentInterestTypes = const [],
  });

  final BusinessModel business;
  final VoidCallback? onViewDetails;
  final VoidCallback? onShowInterest;
  final VoidCallback? onEdit;
  final bool isOwner;
  final List<String> sentInterestTypes;

  static (Color bg, Color fg, IconData icon) chipStyleFor(String label) {
    final normalized = label.toLowerCase();
    if (normalized.contains('fund') ||
        normalized.contains('invest') ||
        normalized.contains('angel')) {
      return (
        AppColors.successBackground,
        AppColors.successText,
        Icons.savings_outlined
      );
    }
    if (normalized.contains('partner') ||
        normalized.contains('collab') ||
        normalized.contains('tech partner')) {
      return (
        AppColors.infoBackground,
        AppColors.infoText,
        Icons.link_rounded
      );
    }
    if (normalized.contains('mentor') || normalized.contains('co-founder')) {
      return (
        AppColors.primarySurface,
        AppColors.primary,
        Icons.school_outlined
      );
    }
    return (
      AppColors.chipPurpleBg,
      AppColors.chipPurpleText,
      Icons.work_outline
    );
  }

  @override
  State<BusinessFeedCard> createState() => _BusinessFeedCardState();
}

class _BusinessFeedCardState extends State<BusinessFeedCard> {
  bool get _allInterestsSent {
    final options = widget.business.lookingFor;
    if (options.isEmpty) return false;
    return options.every(widget.sentInterestTypes.contains);
  }

  bool get _hasPartialInterest =>
      widget.sentInterestTypes.isNotEmpty && !_allInterestsSent;

  String get _interestButtonLabel {
    if (_allInterestsSent) return 'Interest sent';
    if (_hasPartialInterest) return 'Show more interest';
    return 'Show Interest';
  }

  @override
  Widget build(BuildContext context) {
    final business = widget.business;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: widget.isOwner ? AppColors.primary : AppColors.border,
          width: widget.isOwner ? 1.5 : 1,
        ),
      ),
      color: widget.isOwner
          ? AppColors.primarySurface.withValues(alpha: 0.3)
          : AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onViewDetails,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(business),
                    const SizedBox(height: 10),
                    _buildMetaRow(business),
                    if (business.displayDescription.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        business.displayDescription,
                        style: AppTextStyles.body(color: AppColors.textSecondary)
                            .copyWith(fontSize: 13, height: 1.45),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (business.lookingFor.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildLookingFor(business),
                    ],
                    const SizedBox(height: 12),
                    _buildFounderRow(business),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: _buildInterestButton(business),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BusinessModel business) {
    final imageUrl = business.displayThumbnailUrl;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: imageUrl.isNotEmpty
              ? AppCachedImage(
                  imageUrl: imageUrl,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => _placeholderImage(),
                )
              : _placeholderImage(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      business.name,
                      style: AppTextStyles.style(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (business.displayIndustry.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        business.displayIndustry,
                        style: AppTextStyles.style(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (widget.isOwner) ...[
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.store_rounded, size: 10, color: AppColors.primary),
                const SizedBox(width: 3),
                Text(
                  'Yours',
                  style: AppTextStyles.style(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (widget.onEdit != null)
            TextButton(
              onPressed: widget.onEdit,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Edit',
                style: AppTextStyles.style(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: 56,
      height: 56,
      color: AppColors.surfaceMuted,
      child: Icon(Icons.business_outlined, color: AppColors.textSecondary),
    );
  }

  Widget _buildMetaRow(BusinessModel business) {
    return Row(
      children: [
        if (business.location.isNotEmpty) ...[
          Icon(Icons.location_on_outlined,
              size: 15, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            business.location,
            style: AppTextStyles.helper(color: AppColors.textSecondary),
          ),
        ],
        if (business.location.isNotEmpty && business.displayTeamSize.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('•', style: TextStyle(color: AppColors.textSecondary)),
          ),
        if (business.displayTeamSize.isNotEmpty) ...[
          Icon(Icons.groups_outlined, size: 15, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            business.displayTeamSize,
            style: AppTextStyles.helper(color: AppColors.textSecondary),
          ),
        ],
      ],
    );
  }

  Widget _buildLookingFor(BusinessModel business) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Looking for',
          style: AppTextStyles.style(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: business.lookingFor.map(_lookingForChip).toList(),
        ),
      ],
    );
  }

  Widget _lookingForChip(String label) {
    final (bg, fg, icon) = BusinessFeedCard.chipStyleFor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.style(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFounderRow(BusinessModel business) {
    final name = business.displayFounderName;
    if (name.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.surfaceMuted,
          backgroundImage: business.founderPhotoUrl.isNotEmpty
              ? cachedNetworkImageProvider(business.founderPhotoUrl)
              : null,
          child: business.founderPhotoUrl.isEmpty
              ? Text(
                  name[0].toUpperCase(),
                  style: AppTextStyles.style(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      style: AppTextStyles.style(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (business.isVerifiedAlumni) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, size: 16, color: AppColors.success),
                    const SizedBox(width: 4),
                    Text(
                      'Verified Alumni',
                      style: AppTextStyles.helper(color: AppColors.success),
                    ),
                  ],
                ],
              ),
              Text(
                business.founderRole,
                style: AppTextStyles.helper(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInterestButton(BusinessModel business) {
    final canShowInterest =
        !widget.isOwner && business.lookingFor.isNotEmpty && widget.onShowInterest != null;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: widget.isOwner
            ? widget.onViewDetails
            : (canShowInterest ? widget.onShowInterest : null),
        style: FilledButton.styleFrom(
          backgroundColor: _allInterestsSent && !widget.isOwner
              ? AppColors.success
              : AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.surfaceMuted,
          disabledForegroundColor: AppColors.textSecondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_allInterestsSent && !widget.isOwner) ...[
              const Icon(Icons.check_rounded, size: 20),
              const SizedBox(width: 6),
            ],
            Text(
              widget.isOwner ? 'Manage business' : _interestButtonLabel,
              style: AppTextStyles.button(color: AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}
