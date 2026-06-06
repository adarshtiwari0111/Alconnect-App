import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/open_user_profile.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/core/widgets/dot_separated_text.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:flutter/material.dart';

/// People suggestion card for the Explore grid (2-column layout).
class PeopleFeedCard extends StatelessWidget {
  const PeopleFeedCard({
    super.key,
    required this.user,
    required this.isSending,
    required this.onConnect,
  });

  final ConnectionUserModel user;
  final bool isSending;
  final VoidCallback onConnect;

  static const _skillChipColors = [
    (AppColors.infoBackground, AppColors.infoText),
    (AppColors.successBackground, AppColors.successText),
    (AppColors.chipPurpleBg, AppColors.chipPurpleText),
  ];

  @override
  Widget build(BuildContext context) {
    final isConnected = user.connectionStatus == ConnectionStatus.accepted;
    final isPending = user.connectionStatus == ConnectionStatus.pending;
    final roleLine = user.designation.trim().isNotEmpty
        ? user.designation.trim()
        : user.headline.trim();

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border),
      ),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => openUserProfile(
                  user.id,
                  name: user.name,
                  photoUrl: user.photoUrl,
                  headline: user.headline,
                  company: user.company,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _Avatar(user: user),
                      const SizedBox(height: 10),
                      _NameRow(user: user),
                      if (roleLine.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          roleLine,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.helper(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (user.company.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _CompanyRow(company: user.company.trim()),
                      ],
                      if (user.hasEducationMeta) ...[
                        const SizedBox(height: 6),
                        _EducationRow(user: user),
                      ],
                      if (user.skillTags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _SkillChips(tags: user.skillTags.take(2).toList()),
                      ],
                      if (user.mutualConnections > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          user.mutualConnections == 1
                              ? '1 mutual connection'
                              : '${user.mutualConnections} mutual connections',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.helper(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: _ConnectButton(
              isConnected: isConnected,
              isPending: isPending,
              isSending: isSending,
              onConnect: onConnect,
            ),
          ),
        ],
      ),
    );
  }
}

extension _PeopleFeedUserHelpers on ConnectionUserModel {
  bool get hasEducationMeta =>
      department.trim().isNotEmpty || batch.trim().isNotEmpty;

  String get batchDisplay {
    final b = batch.trim();
    if (b.isEmpty) return '';
    if (b.toLowerCase().contains('batch')) return b;
    return '$b Batch';
  }

  List<String> get skillTags {
    final raw = skills.trim();
    if (raw.isEmpty) return const [];
    return raw
        .split(RegExp(r'[,;|]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(3)
        .toList();
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});

  final ConnectionUserModel user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySurface.withValues(alpha: 0.45),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.18),
          width: 1.5,
        ),
      ),
      child: user.photoUrl.isNotEmpty
          ? AppCachedAvatar(imageUrl: user.photoUrl, radius: 30)
          : CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primarySurface,
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: AppTextStyles.titleMedium(color: AppColors.primary),
              ),
            ),
    );
  }
}

class _NameRow extends StatelessWidget {
  const _NameRow({required this.user});

  final ConnectionUserModel user;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            user.name,
            textAlign: TextAlign.center,
            style: AppTextStyles.style(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (user.isVerified) ...[
          const SizedBox(width: 3),
          const Icon(
            Icons.verified_rounded,
            size: 15,
            color: AppColors.success,
          ),
        ],
      ],
    );
  }
}

class _CompanyRow extends StatelessWidget {
  const _CompanyRow({required this.company});

  final String company;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            company[0].toUpperCase(),
            style: AppTextStyles.style(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            company,
            style: AppTextStyles.bodyBold().copyWith(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _EducationRow extends StatelessWidget {
  const _EducationRow({required this.user});

  final ConnectionUserModel user;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.helper(color: AppColors.textSecondary);
    final parts = <String>[
      if (user.department.trim().isNotEmpty) user.department.trim(),
      if (user.batchDisplay.isNotEmpty) user.batchDisplay,
    ];

    if (parts.isEmpty) return const SizedBox.shrink();

    if (parts.length == 1) {
      return Text(
        parts.first,
        textAlign: TextAlign.center,
        style: style,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Text.rich(
      TextSpan(
        style: style,
        children: dotSeparatedSpans(style: style, parts: parts),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _SkillChips extends StatelessWidget {
  const _SkillChips({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        for (var i = 0; i < tags.length; i++)
          _SkillChip(
            label: tags[i],
            colors: PeopleFeedCard._skillChipColors[
                i % PeopleFeedCard._skillChipColors.length],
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.style(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: colors.$2,
        ),
      ),
    );
  }
}

class _ConnectButton extends StatelessWidget {
  const _ConnectButton({
    required this.isConnected,
    required this.isPending,
    required this.isSending,
    required this.onConnect,
  });

  final bool isConnected;
  final bool isPending;
  final bool isSending;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    if (isConnected) {
      return _filledButton(
        onPressed: null,
        backgroundColor: AppColors.success,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_rounded, size: 18),
            const SizedBox(width: 5),
            Text(
              'Connected',
              style: AppTextStyles.button(color: AppColors.white)
                  .copyWith(fontSize: 13),
            ),
          ],
        ),
      );
    }

    if (isPending || isSending) {
      return _filledButton(
        onPressed: null,
        backgroundColor: AppColors.surfaceMuted,
        foregroundColor: AppColors.textSecondary,
        child: isSending
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                'Pending',
                style: AppTextStyles.button(color: AppColors.textSecondary)
                    .copyWith(fontSize: 13),
              ),
      );
    }

    return _filledButton(
      onPressed: onConnect,
      backgroundColor: AppColors.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_add_outlined, size: 18),
          const SizedBox(width: 6),
          Text(
            'Connect',
            style: AppTextStyles.button(color: AppColors.white)
                .copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _filledButton({
    required VoidCallback? onPressed,
    required Widget child,
    Color backgroundColor = AppColors.primary,
    Color? foregroundColor,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor ?? AppColors.white,
          disabledBackgroundColor: AppColors.surfaceMuted,
          disabledForegroundColor: AppColors.textSecondary,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: child,
      ),
    );
  }
}
