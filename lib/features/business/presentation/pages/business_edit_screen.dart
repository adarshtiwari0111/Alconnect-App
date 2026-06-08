import 'dart:io';

import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/business/presentation/constants/business_form_constants.dart';
import 'package:alconnect/features/business/presentation/controllers/business_controller.dart';
import 'package:alconnect/features/business/presentation/widgets/business_cover_image.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';

/// Edit an existing business listing (matches create-flow fields).
class BusinessEditScreen extends StatefulWidget {
  const BusinessEditScreen({super.key, required this.business});

  final BusinessModel business;

  @override
  State<BusinessEditScreen> createState() => _BusinessEditScreenState();
}

class _BusinessEditScreenState extends State<BusinessEditScreen> {
  final _businessCtrl = Get.find<BusinessController>();
  final _formKey = GlobalKey<FormState>();
  final _uploadService = GlobalUploadService();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _aboutCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _websiteCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _visionCtrl;

  String? _selectedIndustry;
  String? _selectedDomain;
  String? _selectedStage;
  int? _estYear;
  final List<String> _lookingFor = [];
  File? _logoFile;
  File? _coverFile;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.business;
    _nameCtrl = TextEditingController(text: b.name);
    _aboutCtrl = TextEditingController(text: b.displayDescription);
    _locationCtrl = TextEditingController(text: b.location);
    _websiteCtrl = TextEditingController(text: b.website);
    _emailCtrl = TextEditingController(text: b.contactEmail);
    _taglineCtrl = TextEditingController(text: b.tagline);
    _visionCtrl = TextEditingController(text: b.vision);
    _selectedIndustry =
        b.category.isNotEmpty ? b.category : null;
    _selectedDomain = b.domain.isNotEmpty ? b.domain : null;
    _selectedStage = b.stage.isNotEmpty ? b.stage : null;
    _estYear = int.tryParse(b.establishmentYear);
    _lookingFor.addAll(b.lookingFor);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _aboutCtrl.dispose();
    _locationCtrl.dispose();
    _websiteCtrl.dispose();
    _emailCtrl.dispose();
    _taglineCtrl.dispose();
    _visionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isLogo) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: isLogo ? 500 : 1200,
      maxHeight: isLogo ? 500 : 600,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        if (isLogo) {
          _logoFile = File(picked.path);
        } else {
          _coverFile = File(picked.path);
        }
      });
    }
  }

  void _showBottomSheet({
    required String title,
    String? subtitle,
    required List<String> items,
    required String? selected,
    required ValueChanged<String> onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.88,
        minChildSize: 0.35,
        expand: false,
        builder: (_, ctrl) => Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                title,
                style: AppTextStyles.style(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  subtitle,
                  style: AppTextStyles.style(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListView.separated(
                controller: ctrl,
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: AppColors.border),
                itemBuilder: (_, i) {
                  final isSelected = selected == items[i];
                  return ListTile(
                    title: Text(
                      items[i],
                      style: AppTextStyles.style(
                        fontSize: 15,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded,
                            color: AppColors.primary, size: 20)
                        : null,
                    onTap: () {
                      onSelect(items[i]);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTextStyles.style(color: AppColors.textSecondary),
      prefixIcon:
          icon != null ? Icon(icon, size: 18, color: AppColors.textSecondary) : null,
      filled: true,
      fillColor: AppColors.surfaceMuted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _pickerField({
    required String label,
    required String value,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return FormField<String>(
      initialValue: value,
      validator: validator,
      builder: (state) {
        final display = state.value ?? value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: enabled
                  ? onTap
                  : () => Get.snackbar(
                        'Select Industry first',
                        'Please select an industry first.',
                        snackPosition: SnackPosition.BOTTOM,
                      ),
              child: InputDecorator(
                decoration: _inputDecoration(label: label, icon: icon).copyWith(
                  errorText: state.errorText,
                  suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                ),
                child: Text(
                  display.isNotEmpty ? display : hint,
                  style: AppTextStyles.style(
                    fontSize: 14,
                    color: display.isNotEmpty
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedIndustry == null) {
      Get.snackbar('Missing field', 'Please select an industry',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_selectedDomain == null) {
      Get.snackbar('Missing field', 'Please select a business domain',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    setState(() => _isSaving = true);
    try {
      var logoUrl = widget.business.logoUrl;
      var coverUrl = widget.business.coverImageUrl;

      if (_logoFile != null) {
        logoUrl = await _uploadService.uploadImage(_logoFile!.path) ?? logoUrl;
      }
      if (_coverFile != null) {
        coverUrl = await _uploadService.uploadImage(_coverFile!.path) ?? coverUrl;
      }

      final model = BusinessModel(
        id: widget.business.id,
        name: _nameCtrl.text.trim(),
        description: _aboutCtrl.text.trim(),
        category: _selectedIndustry ?? '',
        domain: _selectedDomain ?? '',
        ownerId: widget.business.ownerId,
        ownerName: widget.business.ownerName,
        logoUrl: logoUrl,
        coverImageUrl: coverUrl,
        location: _locationCtrl.text.trim(),
        website: _websiteCtrl.text.trim(),
        contactEmail: _emailCtrl.text.trim(),
        contactPhone: widget.business.contactPhone,
        collaborators: widget.business.collaborators,
        tags: widget.business.tags,
        createdAt: widget.business.createdAt,
        updatedAt: DateTime.now(),
        isVerified: widget.business.isVerified,
        viewCount: widget.business.viewCount,
        collaborationCount: widget.business.collaborationCount,
        founderName: widget.business.founderName,
        numberOfEmployees: widget.business.numberOfEmployees,
        tagline: _taglineCtrl.text.trim(),
        vision: _visionCtrl.text.trim(),
        stage: _selectedStage ?? '',
        establishmentYear: _estYear?.toString() ?? '',
        aboutCompany: _aboutCtrl.text.trim(),
        lookingForRole: _lookingFor.join(', '),
        lookingFor: List<String>.from(_lookingFor),
        teamSize: widget.business.teamSize,
        founderPhotoUrl: widget.business.founderPhotoUrl,
        founderRole: widget.business.founderRole,
        isVerifiedAlumni: widget.business.isVerifiedAlumni,
      );

      final ok = await _businessCtrl.updateBusiness(
        widget.business.id,
        model.toUpdatePayload(),
      );

      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
        Get.snackbar(
          'Updated',
          'Business profile saved.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Error',
          _businessCtrl.lastErrorMessage.value ?? 'Failed to update business',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.business;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Edit Business',
          style: AppTextStyles.style(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GestureDetector(
                  onTap: () => _pickImage(false),
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                      image: _coverFile != null
                          ? DecorationImage(
                              image: FileImage(_coverFile!),
                              fit: BoxFit.cover,
                            )
                          : isValidBusinessImageUrl(b.coverImageUrl)
                              ? DecorationImage(
                                  image: cachedNetworkImageProvider(b.coverImageUrl)!,
                                  fit: BoxFit.cover,
                                )
                              : null,
                    ),
                    child: _coverFile == null &&
                            !isValidBusinessImageUrl(b.coverImageUrl)
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Iconsax.image,
                                  size: 40, color: AppColors.textSecondary),
                              const SizedBox(height: 8),
                              Text(
                                'Add Cover Image',
                                style: AppTextStyles.style(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => _pickImage(true),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                          image: _logoFile != null
                              ? DecorationImage(
                                  image: FileImage(_logoFile!),
                                  fit: BoxFit.cover,
                                )
                              : b.logoUrl.isNotEmpty
                                  ? DecorationImage(
                                      image: cachedNetworkImageProvider(b.logoUrl)!,
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                        ),
                        child: _logoFile == null && b.logoUrl.isEmpty
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Iconsax.building_4,
                                      color: AppColors.textSecondary),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Logo',
                                    style: AppTextStyles.style(
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _nameCtrl,
                        decoration: _inputDecoration(label: 'Business Name *'),
                        validator: (v) =>
                            v == null || v.trim().length < 2
                                ? 'Enter business name'
                                : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _pickerField(
                  label: 'Industry *',
                  value: _selectedIndustry ?? '',
                  hint: 'e.g. Technology, Finance,...',
                  icon: Iconsax.briefcase,
                  onTap: () => _showBottomSheet(
                    title: 'Industry',
                    items: BusinessFormConstants.industries,
                    selected: _selectedIndustry,
                    onSelect: (v) => setState(() {
                      _selectedIndustry = v;
                      _selectedDomain = null;
                    }),
                  ),
                  validator: (v) =>
                      (_selectedIndustry ?? '').isEmpty ? 'Required' : null,
                ),
                _pickerField(
                  label: 'Business Domain *',
                  value: _selectedDomain ?? '',
                  hint: _selectedIndustry == null
                      ? 'Select industry first'
                      : 'e.g. AI / ML, SaaS,...',
                  icon: Iconsax.category,
                  enabled: _selectedIndustry != null,
                  onTap: () => _showBottomSheet(
                    title: 'Business Domain',
                    subtitle: _selectedIndustry,
                    items: BusinessFormConstants
                            .domainsByIndustry[_selectedIndustry] ??
                        ['Other'],
                    selected: _selectedDomain,
                    onSelect: (v) => setState(() => _selectedDomain = v),
                  ),
                  validator: (v) =>
                      (_selectedDomain ?? '').isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _aboutCtrl,
                  maxLines: 4,
                  decoration: _inputDecoration(label: 'Business Description *'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                Text(
                  'Business Story',
                  style: AppTextStyles.style(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _taglineCtrl,
                  decoration: _inputDecoration(
                    label: 'Tagline',
                    icon: Iconsax.edit,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _visionCtrl,
                  minLines: 3,
                  maxLines: 5,
                  decoration: _inputDecoration(
                    label: 'Vision',
                    icon: Iconsax.global,
                  ),
                ),
                const SizedBox(height: 16),
                _pickerField(
                  label: 'Business Stage',
                  value: _selectedStage ?? '',
                  hint: 'Select current stage',
                  icon: Iconsax.chart,
                  onTap: () => _showBottomSheet(
                    title: 'Business Stage',
                    items: BusinessFormConstants.stageOptions,
                    selected: _selectedStage,
                    onSelect: (v) => setState(() => _selectedStage = v),
                  ),
                ),
                _pickerField(
                  label: 'Establishment Year',
                  value: _estYear?.toString() ?? '',
                  hint: 'Year founded',
                  icon: Iconsax.calendar,
                  onTap: () => _showBottomSheet(
                    title: 'Establishment Year',
                    items: List.generate(
                      30,
                      (i) => (DateTime.now().year - i).toString(),
                    ),
                    selected: _estYear?.toString(),
                    onSelect: (v) =>
                        setState(() => _estYear = int.tryParse(v)),
                  ),
                ),
                Text(
                  'Looking For',
                  style: AppTextStyles.style(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: BusinessFormConstants.lookingForOptions.map((opt) {
                    final selected = _lookingFor.contains(opt);
                    return GestureDetector(
                      onTap: () => setState(() {
                        if (selected) {
                          _lookingFor.remove(opt);
                        } else {
                          _lookingFor.add(opt);
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          opt,
                          style: AppTextStyles.style(
                            fontSize: 12,
                            color: selected
                                ? AppColors.white
                                : AppColors.textSecondary,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Text(
                  'Contact Information',
                  style: AppTextStyles.style(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationCtrl,
                  decoration:
                      _inputDecoration(label: 'Location', icon: Iconsax.location),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _websiteCtrl,
                  keyboardType: TextInputType.url,
                  decoration:
                      _inputDecoration(label: 'Website', icon: Iconsax.global),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration(
                    label: 'Contact Email *',
                    icon: Iconsax.message,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (!GetUtils.isEmail(v.trim())) return 'Invalid email';
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            'Update Business',
                            style: AppTextStyles.button(color: AppColors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
          if (_businessCtrl.isLoading.value)
            Container(
              color: AppColors.textPrimary.withValues(alpha: 0.2),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }
}
