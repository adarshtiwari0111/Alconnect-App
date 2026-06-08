import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/app_button.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_ui.dart';
import 'package:alconnect/features/explore/presentation/controllers/explore_controller.dart';
import 'package:alconnect/features/jobs/presentation/utils/job_document_utils.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/JobModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Full job listing detail with external apply link.
class JobDetailsPage extends StatelessWidget {
  const JobDetailsPage({super.key, required this.job});

  final Job job;

  static final _dateFormat = DateFormat('dd MMM yyyy');

  static Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: AppTextStyles.helper(),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: AppTextStyles.titleSmall()),
    );
  }

  Widget _bodyText(String text) {
    return Text(text, style: AppTextStyles.body());
  }

  Future<void> _openApplyLink(BuildContext context) async {
    final opened = await openJobApplyLink(job);
    if (!context.mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open application link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.isRegistered<NavigationController>()
        ? Get.find<NavigationController>()
        : null;
    final userId = nav?.currentUser.value?.id ?? '';
    final isOwner = job.isOwnedBy(userId);

    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        title: Text(job.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      bottomNavigationBar: isOwner
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: AppButton(
                  label: 'Edit job',
                  icon: Icons.edit_outlined,
                  onPressed: () async {
                    final updated = await Get.toNamed(
                      AppRoutes.jobPost,
                      arguments: {'job': job},
                    );
                    if (updated == true &&
                        Get.isRegistered<ExploreController>()) {
                      Get.find<ExploreController>().loadJobs(forceRefresh: true);
                    }
                  },
                ),
              ),
            )
          : job.hasApplyLink
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Complete your application on the employer\'s site.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.helper(),
                        ),
                        const SizedBox(height: 10),
                        AuthGradientButton(
                          label: 'Apply via link',
                          icon: Icons.open_in_new_rounded,
                          onPressed: () => _openApplyLink(context),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.surfaceMuted,
                          backgroundImage: job.companyLogoUrl.isNotEmpty
                              ? cachedNetworkImageProvider(job.companyLogoUrl)
                              : null,
                          child: job.companyLogoUrl.isEmpty
                              ? Text(
                                  job.company.isNotEmpty
                                      ? job.company[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    color: AppColors.primary,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(job.company, style: AppTextStyles.titleMedium()),
                              if (job.showsLocation) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        job.location,
                                        style: AppTextStyles.body(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (job.jobType.isNotEmpty) _tagChip(job.jobType),
                                  if (job.workType.isNotEmpty) _tagChip(job.workType),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (job.displayCompensation.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.payments_outlined,
                              size: 20, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              job.displayCompensation,
                              style: AppTextStyles.bodyBold(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (job.applicationDeadline != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.calendar_today_outlined,
                              size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            'Apply by ${_dateFormat.format(job.applicationDeadline!)}',
                            style: AppTextStyles.body(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (job.applicantsCount > 0) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.people_outline,
                              size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            '${job.applicantsCount} applicants',
                            style: AppTextStyles.body(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (job.eligibility != null && job.eligibility!.trim().isNotEmpty) ...[
              const SizedBox(height: 20),
              _sectionTitle('Eligibility'),
              _bodyText(job.eligibility!.trim()),
            ],
            const SizedBox(height: 20),
            _sectionTitle('Job description'),
            _bodyText(
              (job.description ?? '').trim().isNotEmpty
                  ? job.description!.trim()
                  : 'No description available.',
            ),
            if (job.companyAbout != null &&
                job.companyAbout!.trim().isNotEmpty) ...[
              const SizedBox(height: 20),
              _sectionTitle('About the company'),
              _bodyText(job.companyAbout!.trim()),
            ],
            if (job.skillsRequired != null &&
                job.skillsRequired!.trim().isNotEmpty) ...[
              const SizedBox(height: 20),
              _sectionTitle('Skills required'),
              _bodyText(job.skillsRequired!.trim()),
            ],
            if (job.hasDocument) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  final opened = await openJobDocument(job);
                  if (!context.mounted) return;
                  if (!opened) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open job document'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.description_outlined),
                label: Text(
                  job.documentFileName?.isNotEmpty == true
                      ? job.documentFileName!
                      : 'View job document (PDF)',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            if (!isOwner && job.hasApplyLink) ...[
              const SizedBox(height: 24),
              AppButton(
                label: 'Open application form',
                icon: Icons.open_in_new_rounded,
                onPressed: () => _openApplyLink(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
