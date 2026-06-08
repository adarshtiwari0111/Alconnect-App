import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/open_user_profile.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/core/widgets/dot_separated_text.dart';
import 'package:alconnect/models/JobModel.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Job listing card for the Explore feed (Figma layout, app colors).
class JobFeedCard extends StatefulWidget {
  const JobFeedCard({
    super.key,
    required this.job,
    required this.isOwner,
    required this.onApply,
    required this.onEdit,
    required this.onViewDetails,
  });

  final Job job;
  final bool isOwner;
  final VoidCallback onApply;
  final VoidCallback onEdit;
  final VoidCallback onViewDetails;

  @override
  State<JobFeedCard> createState() => _JobFeedCardState();
}

class _JobFeedCardState extends State<JobFeedCard> {
  bool _bookmarked = false;

  static const _actionColumnWidth = 118.0;
  static const _iconSlotWidth = 20.0;

  static const _skillChipColors = [
    (AppColors.infoBackground, AppColors.infoText),
    (AppColors.successBackground, AppColors.successText),
    (Color(0xFFF3E8FF), Color(0xFF6B21A8)),
  ];

  @override
  Widget build(BuildContext context) {
    final job = widget.job;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border),
      ),
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(job),
            const SizedBox(height: 12),
            _buildMetaWithApply(job),
            const SizedBox(height: 10),
            _buildFooter(job),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Job job) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CompanyLogo(job: job),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.title,
                style: AppTextStyles.titleSmall(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      job.company,
                      style: AppTextStyles.bodyBold(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.verified,
                    size: 16,
                    color: AppColors.info,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (job.isNew) ...[
              _NewBadge(),
              const SizedBox(height: 4),
            ],
            _BookmarkButton(
              bookmarked: _bookmarked,
              onPressed: () => setState(() => _bookmarked = !_bookmarked),
            ),
          ],
        ),
      ],
    );
  }

  /// Location + job type on the left; Apply Now on the right.
  Widget _buildMetaWithApply(Job job) {
    final hasLocation = job.locationDisplayLine.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasLocation)
                _MetaRow(
                  icon: Icons.location_on_outlined,
                  text: job.locationDisplayLine,
                ),
              if (hasLocation) const SizedBox(height: 6),
              _MetaRow(
                icon: Icons.work_outline,
                segments: job.hasCompensationMeta
                    ? [job.jobTypeLabel, job.displayCompensation]
                    : [job.jobTypeLabel],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _ApplyButton(
          isOwner: widget.isOwner,
          onApply: widget.onApply,
          onEdit: widget.onEdit,
        ),
      ],
    );
  }

  Widget _buildFooter(Job job) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (job.skillTags.isNotEmpty) _buildSkillTags(job),
        if (job.skillTags.isNotEmpty) const SizedBox(height: 10),
        _buildPostedMeta(job),
        const SizedBox(height: 10),
        Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 10),
        _PostedByRow(
          job: job,
          onViewDetails: widget.onViewDetails,
          onPosterTap: () => openUserProfile(
            job.postedBy,
            name: job.posterDisplayName,
            photoUrl: job.posterPhotoUrl ?? '',
            company: job.company,
          ),
        ),
      ],
    );
  }

  Widget _buildSkillTags(Job job) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < job.skillTags.length; i++)
          _SkillChip(
            label: job.skillTags[i],
            colors: _skillChipColors[i % _skillChipColors.length],
          ),
      ],
    );
  }

  Widget _buildPostedMeta(Job job) {
    final baseStyle = AppTextStyles.helper();
    final posted =
        'Posted ${timeago.format(job.createdAt, locale: 'en_short')} ago';

    if (job.applicantsCount <= 0) {
      return Text(posted, style: baseStyle);
    }

    final n = job.applicantsCount;
    final label = n == 1 ? '1 applicant' : '$n applicants';

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: dotSeparatedSpans(
          style: baseStyle,
          parts: [posted, label],
        ),
      ),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({
    required this.bookmarked,
    required this.onPressed,
  });

  final bool bookmarked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            bookmarked ? Icons.bookmark : Icons.bookmark_outline,
            size: 22,
            color: bookmarked ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  const _ApplyButton({
    required this.isOwner,
    required this.onApply,
    required this.onEdit,
  });

  final bool isOwner;
  final VoidCallback onApply;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _JobFeedCardState._actionColumnWidth,
      height: 36,
      child: FilledButton(
        onPressed: isOwner ? onEdit : onApply,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: AppTextStyles.button().copyWith(fontSize: 13),
        ),
        child: Text(isOwner ? 'Edit' : 'Apply Now'),
      ),
    );
  }
}

class _CompanyLogo extends StatelessWidget {
  const _CompanyLogo({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: job.companyLogoUrl.isNotEmpty
          ? AppCachedImage(
              imageUrl: job.companyLogoUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => _letterFallback(),
            )
          : _letterFallback(),
    );
  }

  Widget _letterFallback() {
    return Center(
      child: Text(
        job.company.isNotEmpty ? job.company[0].toUpperCase() : '?',
        style: AppTextStyles.titleMedium(color: AppColors.primary),
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.successBackground,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'New',
        style: AppTextStyles.style(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.successText,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    this.text,
    this.segments,
  }) : assert(text != null || segments != null);

  final IconData icon;
  final String? text;
  final List<String>? segments;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.body(color: AppColors.textSecondary);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: _JobFeedCardState._iconSlotWidth,
          child: Icon(icon, size: 16, color: AppColors.textSecondary),
        ),
        Expanded(
          child: segments != null && segments!.length > 1
              ? Text.rich(
                  TextSpan(
                    style: style,
                    children: dotSeparatedSpans(style: style, parts: segments!),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              : Text(
                  text ?? segments!.first,
                  style: style,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ],
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label, required this.colors});

  final String label;
  final (Color bg, Color fg) colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.style(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: colors.$2,
        ),
      ),
    );
  }
}

class _PostedByRow extends StatelessWidget {
  const _PostedByRow({
    required this.job,
    required this.onViewDetails,
    required this.onPosterTap,
  });

  final Job job;
  final VoidCallback onViewDetails;
  final VoidCallback onPosterTap;

  @override
  Widget build(BuildContext context) {
    final name = job.posterDisplayName;
    final photoUrl = job.posterPhotoUrl?.trim() ?? '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onPosterTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Text('Posted by', style: AppTextStyles.helper()),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 12,
                  backgroundColor:
                      AppColors.primary.withValues(alpha: 0.15),
                  backgroundImage:
                      photoUrl.isNotEmpty
                          ? cachedNetworkImageProvider(photoUrl)
                          : null,
                  child: photoUrl.isEmpty
                      ? Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: AppTextStyles.style(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    name,
                    style: AppTextStyles.bodyBold(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        _ViewDetailsLink(onPressed: onViewDetails),
      ],
    );
  }
}

class _ViewDetailsLink extends StatelessWidget {
  const _ViewDetailsLink({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        highlightColor: AppColors.primary.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'View Details',
                style: AppTextStyles.link().copyWith(fontSize: 13),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
