import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_ui.dart';
import 'package:alconnect/features/jobs/data/services/JobServices.dart';
import 'package:alconnect/features/jobs/presentation/utils/job_document_utils.dart';
import 'package:alconnect/features/jobs/presentation/widgets/post_job_ui.dart';
import 'package:alconnect/models/JobModel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Two-step form for creating or editing a job / internship listing.
class PostJobPage extends StatefulWidget {
  const PostJobPage({super.key});

  @override
  State<PostJobPage> createState() => _PostJobPageState();
}

class _PostJobPageState extends State<PostJobPage> {
  final _stepOneKey = GlobalKey<FormState>();
  final _stepTwoKey = GlobalKey<FormState>();

  final _companyController = TextEditingController();
  final _titleController = TextEditingController();
  final _compensationController = TextEditingController();
  final _locationController = TextEditingController();
  final _eligibilityController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _companyAboutController = TextEditingController();
  final _skillsController = TextEditingController();
  final _applyLinkController = TextEditingController();

  final _uploadService = GlobalUploadService();

  int _step = 0;
  String _workType = 'Remote';
  String _jobType = 'Full-time';
  DateTime? _applicationDeadline;

  String? _editingJobId;
  String? _existingDocumentFileName;
  String? _pickedFilePath;
  String? _pickedFileName;
  bool _isInternshipEntry = false;
  bool _isSubmitting = false;
  bool _isUploadingDocument = false;

  bool get _isEditing => _editingJobId != null && _editingJobId!.isNotEmpty;

  bool get _isInternship =>
      _jobType.toLowerCase() == 'internship' || _isInternshipEntry;

  bool get _isOnSite => _workType == 'On-site';

  String get _pageTitle {
    if (_isEditing) {
      return _isInternship ? 'Edit Internship' : 'Edit Job';
    }
    return _isInternship ? 'Create Internship' : 'Create Job';
  }

  String get _submitLabel =>
      _isEditing ? 'Save changes' : (_isInternship ? 'Post Internship' : 'Create');

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map && args['job'] is Job) {
      _populateFromJob(args['job'] as Job);
    } else if (args is Map && args['jobType'] is String) {
      final fromArgs = (args['jobType'] as String).trim();
      _isInternshipEntry = fromArgs.toLowerCase() == 'internship';
      _jobType = _normalizeJobType(fromArgs);
    }
  }

  void _populateFromJob(Job job) {
    _editingJobId = job.id;
    _jobType = _normalizeJobType(
      job.jobType.isNotEmpty ? job.jobType : 'Full-time',
    );
    _workType = _normalizeWorkType(
      job.workType.isNotEmpty ? job.workType : 'Remote',
    );
    _isInternshipEntry = _jobType.toLowerCase() == 'internship';
    _companyController.text = job.company;
    _titleController.text = job.title;
    _compensationController.text = job.compensation ?? job.salaryRange;
    _applicationDeadline = job.applicationDeadline;
    _eligibilityController.text = job.eligibility ?? '';
    _descriptionController.text = job.description ?? '';
    _companyAboutController.text = job.companyAbout ?? '';
    _skillsController.text = job.skillsRequired ?? '';
    _applyLinkController.text = job.applyLink ?? '';
    _existingDocumentFileName = job.documentFileName;
    if (_workType == 'On-site') {
      final loc = job.location.trim();
      final normalized = loc.toLowerCase().replaceAll(' ', '');
      if (loc.isNotEmpty &&
          normalized != 'onsite' &&
          normalized != 'on-site' &&
          normalized != 'remote') {
        _locationController.text = loc;
      }
    }
  }

  String _normalizeJobType(String value) {
    switch (value.toLowerCase()) {
      case 'part-time':
      case 'part time':
      case 'parttime':
        return 'Part-time';
      case 'internship':
        return 'Internship';
      default:
        return 'Full-time';
    }
  }

  String _normalizeWorkType(String value) {
    switch (value.toLowerCase().replaceAll(' ', '')) {
      case 'remote':
      case 'wfh':
      case 'workfromhome':
        return 'Remote';
      default:
        return 'On-site';
    }
  }

  @override
  void dispose() {
    _companyController.dispose();
    _titleController.dispose();
    _compensationController.dispose();
    _locationController.dispose();
    _eligibilityController.dispose();
    _descriptionController.dispose();
    _companyAboutController.dispose();
    _skillsController.dispose();
    _applyLinkController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final initial = _applicationDeadline ?? now.add(const Duration(days: 30));
    final theme = Theme.of(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
      helpText: 'Application deadline',
      builder: (context, child) {
        return Theme(
          data: theme,
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _applicationDeadline = picked);
    }
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    if (file.path == null || file.path!.isEmpty) return;

    setState(() {
      _pickedFilePath = file.path;
      _pickedFileName = file.name;
    });
  }

  void _clearDocument() {
    setState(() {
      _pickedFilePath = null;
      _pickedFileName = null;
    });
  }

  void _goToStepTwo() {
    if (!_stepOneKey.currentState!.validate()) return;
    if (_applicationDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an application deadline')),
      );
      return;
    }
    if (_isOnSite && _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter job location for on-site roles')),
      );
      return;
    }
    setState(() => _step = 1);
  }

  void _goToStepOne() {
    setState(() => _step = 0);
  }

  Future<void> _submitJob() async {
    if (!_stepTwoKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      String? documentUrl;
      String? documentFileName;
      String? documentMimeType;

      if (_pickedFilePath != null && _pickedFileName != null) {
        setState(() => _isUploadingDocument = true);
        documentUrl = await _uploadService.uploadDocument(_pickedFilePath!);
        setState(() => _isUploadingDocument = false);

        if (documentUrl == null || documentUrl.isEmpty) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload job document')),
          );
          return;
        }
        documentFileName = _pickedFileName;
        documentMimeType = mimeTypeFromFileName(_pickedFileName!);
      }

      final job = <String, dynamic>{
        'title': _titleController.text.trim(),
        'company': _companyController.text.trim(),
        'compensation': _compensationController.text.trim(),
        'applicationDeadline': _applicationDeadline!.toIso8601String(),
        'workType': _workType,
        'location': _isOnSite
            ? _locationController.text.trim()
            : 'Remote',
        'eligibility': _eligibilityController.text.trim(),
        'description': _descriptionController.text.trim(),
        'companyAbout': _companyAboutController.text.trim(),
        'skillsRequired': _skillsController.text.trim(),
        'applyLink': _applyLinkController.text.trim(),
        'jobType': _jobType,
        if (documentUrl != null) 'documentUrl': documentUrl,
        if (documentFileName != null) 'documentFileName': documentFileName,
        if (documentMimeType != null) 'documentMimeType': documentMimeType,
      };

      final jobServices = Get.find<JobServices>();
      final response = _isEditing
          ? await jobServices.updateJob(_editingJobId!, job)
          : await jobServices.createJob(job);

      if (!mounted) return;

      final success = response != null &&
          (_isEditing ? response.statusCode == 200 : response.statusCode == 201);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Job updated successfully' : 'Job posted successfully',
            ),
          ),
        );
        Get.back(result: true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Failed to update job' : 'Failed to post job',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isUploadingDocument = false;
        });
      }
    }
  }

  Widget _buildStepOne() {
    return Form(
      key: _stepOneKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostJobField(
            label: 'Company Name',
            child: PostJobTextFormField(
              controller: _companyController,
              hint: 'Enter company name',
              icon: Icons.business_outlined,
              enabled: !_isSubmitting,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter company name' : null,
            ),
          ),
          PostJobField(
            label: 'Job Title',
            child: PostJobTextFormField(
              controller: _titleController,
              hint: 'Enter job title',
              icon: Icons.work_outline,
              enabled: !_isSubmitting,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter job title' : null,
            ),
          ),
          PostJobField(
            label: 'Compensation',
            child: PostJobTextFormField(
              controller: _compensationController,
              hint: 'Enter salary details',
              icon: Icons.payments_outlined,
              enabled: !_isSubmitting,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter compensation' : null,
            ),
          ),
          PostJobField(
            label: 'Application Deadline',
            child: PostJobDeadlineField(
              selectedDate: _applicationDeadline,
              enabled: !_isSubmitting,
              onPick: _pickDeadline,
            ),
          ),
          PostJobField(
            label: 'Work Type',
            child: PostJobWorkTypeToggle(
              selected: _workType,
              enabled: !_isSubmitting,
              onChanged: (v) {
                setState(() {
                  _workType = v;
                  if (v == 'Remote') _locationController.clear();
                });
              },
            ),
          ),
          if (_isOnSite)
            PostJobField(
              label: 'Location',
              helper: 'e.g. Bangalore, India or office address.',
              child: PostJobTextFormField(
                controller: _locationController,
                hint: 'Enter job location',
                icon: Icons.location_on_outlined,
                enabled: !_isSubmitting,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Enter location for on-site jobs'
                    : null,
              ),
            ),
          PostJobField(
            label: 'Eligibility',
            helper: 'e.g. 3+ years of experience in tech field.',
            child: PostJobTextFormField(
              controller: _eligibilityController,
              hint: 'Describe eligibility requirements',
              icon: Icons.search,
              enabled: !_isSubmitting,
              maxLines: 3,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter eligibility' : null,
            ),
          ),
          AuthGradientButton(
            label: 'Next',
            icon: Icons.arrow_forward_rounded,
            onPressed: _isSubmitting ? null : _goToStepTwo,
          ),
          const PostJobSecurityNote(),
        ],
      ),
    );
  }

  Widget _buildStepTwo() {
    return Form(
      key: _stepTwoKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostJobField(
            label: 'Job Description',
            child: PostJobMultilineField(
              controller: _descriptionController,
              hint: 'Write description...',
              icon: Icons.description_outlined,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter job description'
                  : null,
            ),
          ),
          PostJobField(
            label: 'About your company',
            child: PostJobMultilineField(
              controller: _companyAboutController,
              hint: 'Write a short description of your company...',
              icon: Icons.business_outlined,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter company description'
                  : null,
            ),
          ),
          PostJobField(
            label: 'Skills Required',
            child: PostJobTextFormField(
              controller: _skillsController,
              hint: 'Enter skills e.g. Figma, HTML, CSS',
              icon: Icons.star_outline,
              enabled: !_isSubmitting,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter required skills' : null,
            ),
          ),
          PostJobField(
            label: 'Link to apply',
            child: PostJobTextFormField(
              controller: _applyLinkController,
              hint: 'Enter application link',
              icon: Icons.link,
              keyboardType: TextInputType.url,
              enabled: !_isSubmitting,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Enter application link';
                }
                final uri = Uri.tryParse(v.trim());
                if (uri == null || !uri.hasScheme) {
                  return 'Enter a valid URL';
                }
                return null;
              },
            ),
          ),
          PostJobPdfUpload(
            fileName: _pickedFileName,
            existingFileName: _existingDocumentFileName,
            enabled: !_isSubmitting,
            onPick: _pickDocument,
            onClear: _pickedFileName != null ? _clearDocument : null,
          ),
          if (_isSubmitting)
            Column(
              children: [
                const CircularProgressIndicator(color: AppColors.primary),
                if (_isUploadingDocument) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Uploading document…',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ],
            )
          else
            AuthGradientButton(
              label: _submitLabel,
              onPressed: _submitJob,
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = PostJobColors.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PostJobHeader(
                      title: _pageTitle,
                      onBack: _step == 1 ? _goToStepOne : null,
                    ),
                    if (_step == 0) _buildStepOne() else _buildStepTwo(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
