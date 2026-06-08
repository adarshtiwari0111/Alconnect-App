import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VerificationDocumentScreen extends StatefulWidget {
  const VerificationDocumentScreen({super.key});

  @override
  State<VerificationDocumentScreen> createState() =>
      _VerificationDocumentScreenState();
}

class _VerificationDocumentScreenState
    extends State<VerificationDocumentScreen> {
  late final AuthSignupController _draft;
  String? _pickedFilePath;
  String? _pickedFileName;
  String? _selectedDocType;
  bool _uploading = false;

  bool get _isRecruiter =>
      _draft.roleName.value.trim().toUpperCase() == 'RECRUITER';

  List<Map<String, String>> get _docOptions => _isRecruiter
      ? [
          {'value': 'gst', 'label': 'GST Certificate'},
          {'value': 'company_id', 'label': 'Company ID Card'},
          {'value': 'offer_letter', 'label': 'Offer Letter (on letterhead)'},
          {'value': 'business_card', 'label': 'Business Registration'},
        ]
      : [
          {'value': 'degree', 'label': 'Degree Certificate'},
          {'value': 'marksheet', 'label': 'Final Year Marksheet'},
          {'value': 'student_id', 'label': 'Old Student ID Card'},
          {'value': 'provisional', 'label': 'Provisional Certificate'},
        ];

  String get _screenTitle =>
      _isRecruiter ? 'Verify your company' : 'Verify your alumni status';

  String get _screenSubtitle => _isRecruiter
      ? 'Upload a company document so we can verify your recruiter account. '
        'This is reviewed within 24-48 hours.'
      : 'Upload a document from your college to prove your alumni status. '
        'This is reviewed within 24-48 hours.';

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.size > 5 * 1024 * 1024) {
      Get.snackbar('File too large', 'Maximum file size is 5 MB',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    setState(() {
      _pickedFilePath = file.path;
      _pickedFileName = file.name;
    });
  }

  Future<void> _submit() async {
    if (_selectedDocType == null) {
      Get.snackbar('Document type', 'Please select the type of document',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_pickedFilePath == null) {
      Get.snackbar('Document', 'Please upload your document',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    setState(() => _uploading = true);
    Get.find<SplashController>().isLoading.value = true;

    try {
      final url = await GlobalUploadService().uploadDocument(_pickedFilePath!);
      if (url == null || url.isEmpty) {
        Get.snackbar('Upload failed',
            'Could not upload document. Please try again.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      _draft.documentUrl.value = url;
      _draft.documentType.value = _selectedDocType!;
      _draft.verificationStatus.value = 'pending_document';

      Get.toNamed(AppRoutes.onboardingEducation);
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _uploading = false);
      Get.find<SplashController>().isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final splash = Get.find<SplashController>();
    return Stack(
      children: [
        AuthFigmaCardScaffold(
          onBack: () => Get.back(),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthPageTitle(
                title: _screenTitle,
                subtitle: _screenSubtitle,
              ),
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                   const Icon(Icons.info_outline,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your account will be active immediately. '
                        'Job posting, events, and business features '
                        'unlock after document approval.',
                        style: AppTextStyles.helper(
                            color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              AuthLabeledField(
                label: 'Document type',
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedDocType,
                  hint: Text(
                    'Select document type',
                    style: AppTextStyles.inputHint(
                        color: AppColors.textSecondary),
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surfaceMuted,
                    prefixIcon: Icon(Icons.description_outlined,
                        size: 20, color: AppColors.textSecondary),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 1.5),
                    ),
                  ),
                  items: _docOptions
                      .map((opt) => DropdownMenuItem<String>(
                            value: opt['value'],
                            child: Text(
                              opt['label']!,
                              style: AppTextStyles.input(),
                            ),
                          ))
                      .toList(),
                  onChanged: _uploading
                      ? null
                      : (v) => setState(() => _selectedDocType = v),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _uploading ? null : _pickFile,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 20, horizontal: 16),
                  decoration: BoxDecoration(
                    color: _pickedFilePath != null
                        ? AppColors.primarySurface
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _pickedFilePath != null
                          ? AppColors.primary
                          : AppColors.border,
                      width: _pickedFilePath != null ? 1.5 : 1,
                    ),
                  ),
                  child: _pickedFilePath == null
                      ? Column(
                          children: [
                            Icon(Icons.upload_file_outlined,
                                size: 32, color: AppColors.textSecondary),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to upload',
                              style: AppTextStyles.body(
                                      color: AppColors.textPrimary)
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'PDF, JPG or PNG · Max 5 MB',
                              style: AppTextStyles.helper(
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            const Icon(Icons.check_circle_outline,
                                color: AppColors.primary, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _pickedFileName ?? 'Document selected',
                                style: AppTextStyles.body(
                                    color: AppColors.textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: _uploading
                                  ? null
                                  : () => setState(() {
                                        _pickedFilePath = null;
                                        _pickedFileName = null;
                                      }),
                              child: Text(
                                'Change',
                                style: AppTextStyles.helper(
                                    color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
              AuthPrimaryButton(
                label: _uploading ? 'Uploading...' : 'Submit & Continue',
                icon: Icons.arrow_forward_rounded,
                onPressed: _uploading ? null : _submit,
              ),
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }
}
