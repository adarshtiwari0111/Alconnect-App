import 'dart:io';

import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/features/business/presentation/controllers/business_controller.dart';
import 'package:alconnect/features/explore/presentation/controllers/explore_controller.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';

class CreateBusinessScreen extends StatefulWidget {
  const CreateBusinessScreen({super.key});

  @override
  State<CreateBusinessScreen> createState() => _CreateBusinessScreenState();
}

class _CreateBusinessScreenState extends State<CreateBusinessScreen> {
  final _businessCtrl = Get.find<BusinessController>();
  final _navCtrl = Get.find<NavigationController>();

  int _step = 1;
  bool _isSubmitting = false;
  bool _showErrors = false;

  final _nameCtrl = TextEditingController();
  final _founderCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String? _employeeCount;
  String? _selectedIndustry;
  String? _selectedDomain;
  File? _logoFile;
  File? _coverFile;

  final _taglineCtrl = TextEditingController();
  final _visionCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  String? _stage;
  int? _estYear;

  final List<String> _lookingFor = [];
  final _emailCtrl = TextEditingController();

  static const _employeeOptions = [
    'Solo founder',
    '2-5',
    '5-10',
    '10-50',
    '50-200',
    '200+',
  ];

  static const _stageOptions = [
    'Idea',
    'MVP',
    'Beta / Pilot',
    'Early Revenue',
    'Growth',
    'Scaling',
    'Established',
  ];

  static const _stageDescriptions = {
    'Idea': 'Just an idea, no product yet',
    'MVP': 'Minimum viable product built',
    'Beta / Pilot': 'Testing with a small group',
    'Early Revenue': 'First paying customers',
    'Growth': 'Consistent revenue, expanding',
    'Scaling': 'Growing rapidly',
    'Established': 'Stable, profitable business',
  };

  static const _lookingForOptions = [
    'Intern',
    'Co-founder',
    'Mentor',
    'Hiring',
    'Raise Fund',
    'Angel Investor',
    'Partnership',
    'Collaboration',
    'Tech Partner',
    'Customer / Client',
  ];

  static const _industries = [
    'Technology',
    'Education & EdTech',
    'Finance & FinTech',
    'Health & MedTech',
    'E-Commerce & Retail',
    'Food & Beverage',
    'Sustainability & CleanTech',
    'Infrastructure & Real Estate',
    'Mobility & Logistics',
    'Media & Creative',
    'Marketing & AdTech',
    'HR & Talent',
    'Legal & Compliance',
    'Manufacturing & Deep Tech',
    'Events & Social',
    'Agriculture',
    'Consulting',
    'Other',
  ];

  static const _domainsByIndustry = <String, List<String>>{
    'Technology': [
      'Software Development',
      'Artificial Intelligence / ML',
      'Cybersecurity',
      'Cloud Computing',
      'Blockchain / Web3',
      'IoT',
      'AR / VR',
      'Data Analytics',
      'SaaS / Product',
      'DevTools',
      'Other',
    ],
    'Education & EdTech': [
      'E-Learning Platform',
      'Coaching / Tutoring',
      'Skill Development',
      'Test Preparation',
      'Campus Tools',
      'Other',
    ],
    'Finance & FinTech': [
      'Payments / UPI',
      'Investment Platform',
      'Insurance Tech',
      'Accounting',
      'Lending / Credit',
      'Other',
    ],
    'Health & MedTech': [
      'Telemedicine',
      'Mental Health',
      'Fitness & Wellness',
      'Health Monitoring',
      'Medical Devices',
      'Other',
    ],
    'E-Commerce & Retail': [
      'D2C Brand',
      'Marketplace',
      'Supply Chain',
      'Quick Commerce',
      'Fashion & Apparel',
      'Other',
    ],
    'Food & Beverage': [
      'Food Delivery',
      'Cloud Kitchen',
      'Restaurant Tech',
      'Nutrition & Diet',
      'Farm-to-Fork',
      'Other',
    ],
    'Sustainability & CleanTech': [
      'Renewable Energy',
      'Waste Management',
      'Electric Vehicles',
      'AgriTech',
      'Water Technology',
      'Other',
    ],
    'Infrastructure & Real Estate': [
      'Real Estate',
      'Smart Cities',
      'Interior Design',
      'Architecture',
      'Facility Management',
      'Other',
    ],
    'Mobility & Logistics': [
      'Transportation',
      'Last Mile Delivery',
      'Fleet Management',
      'Travel & Tourism',
      'Drone Technology',
      'Other',
    ],
    'Media & Creative': [
      'Content Creation',
      'Gaming',
      'Music / Audio',
      'Video Production',
      'Graphic Design',
      'Other',
    ],
    'Marketing & AdTech': [
      'Digital Marketing',
      'Influencer Marketing',
      'SEO / SEM',
      'PR & Communications',
      'Market Research',
      'Other',
    ],
    'HR & Talent': [
      'Recruitment / HRTech',
      'Freelance Platform',
      'Corporate Training',
      'Payroll Management',
      'Remote Work Tools',
      'Other',
    ],
    'Legal & Compliance': [
      'LegalTech',
      'Compliance Management',
      'IP & Patents',
      'Contract Management',
      'Other',
    ],
    'Manufacturing & Deep Tech': [
      'Robotics',
      '3D Printing',
      'Semiconductor',
      'Aerospace',
      'Defence Tech',
      'Other',
    ],
    'Events & Social': [
      'Event Management',
      'Social Networking',
      'Community Platform',
      'Sports & Recreation',
      'Entertainment',
      'Other',
    ],
    'Agriculture': ['AgriTech', 'Farm Equipment', 'Crop Management', 'Other'],
    'Consulting': ['Strategy', 'IT Consulting', 'Management', 'Other'],
    'Other': ['Other'],
  };

  @override
  void initState() {
    super.initState();
    final user = _navCtrl.currentUser.value;
    _founderCtrl.text = user?.name ?? '';
    _emailCtrl.text = user?.email ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _founderCtrl.dispose();
    _locationCtrl.dispose();
    _taglineCtrl.dispose();
    _visionCtrl.dispose();
    _aboutCtrl.dispose();
    _websiteCtrl.dispose();
    _emailCtrl.dispose();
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

  bool _step1Valid() =>
      _nameCtrl.text.trim().length >= 2 &&
      _locationCtrl.text.trim().isNotEmpty &&
      _employeeCount != null &&
      _selectedIndustry != null &&
      _selectedDomain != null;

  bool _step2Valid() =>
      _taglineCtrl.text.trim().isNotEmpty && _stage != null;

  void _showBottomSheet({
    required String title,
    String? subtitle,
    required List<String> items,
    required String? selected,
    Map<String, String>? descriptions,
    required void Function(String) onSelect,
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
                    subtitle: descriptions != null &&
                            descriptions[items[i]] != null
                        ? Text(
                            descriptions[items[i]]!,
                            style: AppTextStyles.style(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : null,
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

  Widget _field({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    required IconData icon,
    int minLines = 1,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label, required: required),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            minLines: minLines,
            maxLines: maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            onChanged: (_) => setState(() {}),
            style: AppTextStyles.style(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.style(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
              counterText: maxLength != null ? null : '',
              filled: true,
              fillColor: AppColors.surfaceMuted,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) => Row(
        children: [
          Text(
            text,
            style: AppTextStyles.style(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (required)
            Text(
              ' *',
              style: AppTextStyles.style(fontSize: 13, color: AppColors.error),
            ),
        ],
      );

  Widget _tappableField({
    required String label,
    required String value,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
    bool required = false,
    bool enabled = true,
    bool hasError = false,
  }) {
    final disabledAlpha = enabled ? 1.0 : 0.4;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label, required: required),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: enabled
                ? onTap
                : () {
                    Get.snackbar(
                      'Select Industry first',
                      'Please select an industry first.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: enabled
                    ? AppColors.surfaceMuted
                    : AppColors.surfaceMuted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError && _showErrors
                      ? AppColors.error
                      : value.isNotEmpty
                          ? AppColors.primary
                          : AppColors.border,
                  width: value.isNotEmpty ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: AppColors.textSecondary
                        .withValues(alpha: disabledAlpha),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      value.isNotEmpty ? value : hint,
                      style: AppTextStyles.style(
                        fontSize: 14,
                        color: value.isNotEmpty
                            ? AppColors.textPrimary
                            : AppColors.textSecondary
                                .withValues(alpha: disabledAlpha),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary
                        .withValues(alpha: disabledAlpha),
                  ),
                ],
              ),
            ),
          ),
          if (hasError && _showErrors && value.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(
                'This field is required',
                style: AppTextStyles.style(
                  fontSize: 11,
                  color: AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _imagePicker({
    required File? file,
    required bool isLogo,
  }) {
    if (isLogo) {
      return GestureDetector(
        onTap: () => _pickImage(true),
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: file != null ? AppColors.primary : AppColors.border,
              width: file != null ? 1.5 : 1,
            ),
            image: file != null
                ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
                : null,
          ),
          child: file == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Iconsax.building_4, size: 28, color: AppColors.primary),
                    const SizedBox(height: 4),
                    Text(
                      'Logo',
                      style: AppTextStyles.style(
                        fontSize: 10,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                )
              : null,
        ),
      );
    }

    return GestureDetector(
      onTap: () => _pickImage(false),
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: file != null ? AppColors.primary : AppColors.border,
          ),
          image: file != null
              ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
              : null,
        ),
        child: file == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.image, size: 32, color: AppColors.textSecondary),
                  const SizedBox(height: 8),
                  Text(
                    'Add Cover Photo (optional)',
                    style: AppTextStyles.style(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              )
            : const Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.black54,
                    child: Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _imagePicker(file: _coverFile, isLogo: false),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _imagePicker(file: _logoFile, isLogo: true),
            const SizedBox(width: 14),
            Expanded(
              child: _field(
                ctrl: _nameCtrl,
                label: 'Company Name',
                hint: 'e.g. Flashbuild',
                icon: Iconsax.building_3,
                required: true,
              ),
            ),
          ],
        ),
        _field(
          ctrl: _founderCtrl,
          label: 'Founder Name',
          hint: 'e.g. Samarjeet',
          icon: Iconsax.user,
          required: true,
        ),
        _field(
          ctrl: _locationCtrl,
          label: 'Location',
          hint: 'e.g. Jaipur, Rajasthan',
          icon: Iconsax.location,
          required: true,
        ),
        _tappableField(
          label: 'Number of Employees',
          value: _employeeCount ?? '',
          hint: 'Select team size',
          icon: Iconsax.people,
          required: true,
          hasError: _employeeCount == null,
          onTap: () => _showBottomSheet(
            title: 'Team Size',
            items: _employeeOptions,
            selected: _employeeCount,
            onSelect: (v) => setState(() => _employeeCount = v),
          ),
        ),
        _tappableField(
          label: 'Industry',
          value: _selectedIndustry ?? '',
          hint: 'e.g. Technology, Finance,...',
          icon: Iconsax.briefcase,
          required: true,
          hasError: _selectedIndustry == null,
          onTap: () => _showBottomSheet(
            title: 'Industry',
            items: _industries,
            selected: _selectedIndustry,
            onSelect: (v) => setState(() {
              _selectedIndustry = v;
              _selectedDomain = null;
            }),
          ),
        ),
        _tappableField(
          label: 'Business Domain',
          value: _selectedDomain ?? '',
          hint: _selectedIndustry == null
              ? 'Select industry first'
              : 'e.g. AI / ML, SaaS,...',
          icon: Iconsax.category,
          required: true,
          enabled: _selectedIndustry != null,
          hasError: _selectedDomain == null,
          onTap: () => _showBottomSheet(
            title: 'Business Domain',
            subtitle: _selectedIndustry,
            items: _domainsByIndustry[_selectedIndustry] ?? ['Other'],
            selected: _selectedDomain,
            onSelect: (v) => setState(() => _selectedDomain = v),
          ),
        ),
        if (_selectedIndustry != null && _selectedDomain == null) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: (_domainsByIndustry[_selectedIndustry] ?? [])
                .take(4)
                .map(
                  (d) => GestureDetector(
                    onTap: () => setState(() => _selectedDomain = d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        d,
                        style: AppTextStyles.style(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
        ],
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(
          ctrl: _taglineCtrl,
          label: 'Tagline',
          hint: 'e.g. Connect The Dots',
          icon: Iconsax.edit,
          required: true,
        ),
        _field(
          ctrl: _visionCtrl,
          label: 'Vision',
          hint: 'What is your long-term vision?',
          icon: Iconsax.global,
          minLines: 3,
          maxLines: 5,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _tappableField(
            label: 'Business Stage',
            value: _stage ?? '',
            hint: 'e.g. Idea, MVP, Scaling,...',
            icon: Iconsax.chart,
            required: true,
            hasError: _stage == null,
            onTap: () => _showBottomSheet(
              title: 'Business Stage',
              items: _stageOptions,
              selected: _stage,
              descriptions: _stageDescriptions,
              onSelect: (v) => setState(() => _stage = v),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Text(
            'Share the current stage of your business.',
            style: AppTextStyles.style(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.lightbulb_outline_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tip: Add clear details to help others understand your business better.',
                  style: AppTextStyles.style(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        _tappableField(
          label: 'Establishment Year',
          value: _estYear?.toString() ?? '',
          hint: 'e.g. ${DateTime.now().year - 2}',
          icon: Iconsax.calendar,
          onTap: () => _showBottomSheet(
            title: 'Establishment Year',
            items: List.generate(
              30,
              (i) => (DateTime.now().year - i).toString(),
            ),
            selected: _estYear?.toString(),
            onSelect: (v) => setState(() => _estYear = int.tryParse(v)),
          ),
        ),
        _field(
          ctrl: _aboutCtrl,
          label: 'About Your Company',
          hint: 'Write a short description...',
          icon: Iconsax.document_text,
          minLines: 4,
          maxLines: 6,
          maxLength: 500,
        ),
        _field(
          ctrl: _websiteCtrl,
          label: 'Website Link',
          hint: 'e.g. www.yourwebsite.com',
          icon: Iconsax.global,
          keyboardType: TextInputType.url,
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Looking For'),
        const SizedBox(height: 6),
        Text(
          'Select all that apply',
          style: AppTextStyles.style(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _lookingForOptions.map((opt) {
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  opt,
                  style: AppTextStyles.style(
                    fontSize: 13,
                    color: selected ? AppColors.white : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        _field(
          ctrl: _emailCtrl,
          label: 'Business Contact Email',
          hint: 'e.g. hello@yourcompany.com',
          icon: Iconsax.message,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.preview_rounded,
                      color: AppColors.primary, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'How your card will appear',
                    style: AppTextStyles.style(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                      image: _logoFile != null
                          ? DecorationImage(
                              image: FileImage(_logoFile!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _logoFile == null
                        ? Center(
                            child: Text(
                              _nameCtrl.text.isNotEmpty
                                  ? _nameCtrl.text[0].toUpperCase()
                                  : 'B',
                              style: AppTextStyles.style(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameCtrl.text.isNotEmpty
                              ? _nameCtrl.text
                              : 'Your Business',
                          style: AppTextStyles.style(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (_selectedDomain != null)
                          Text(
                            _selectedDomain!,
                            style: AppTextStyles.style(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        if (_locationCtrl.text.isNotEmpty)
                          Text(
                            _locationCtrl.text,
                            style: AppTextStyles.style(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_taglineCtrl.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _taglineCtrl.text,
                  style: AppTextStyles.style(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              if (_lookingFor.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _lookingFor
                      .map(
                        (t) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            t,
                            style: AppTextStyles.style(
                              fontSize: 10,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      var logoUrl = '';
      var coverUrl = '';

      if (_logoFile != null) {
        logoUrl = await GlobalUploadService().uploadImage(_logoFile!.path) ?? '';
      }
      if (_coverFile != null) {
        coverUrl =
            await GlobalUploadService().uploadImage(_coverFile!.path) ?? '';
      }

      final user = _navCtrl.currentUser.value;
      final role = user?.role.toUpperCase() ?? '';

      final data = {
        'name': _nameCtrl.text.trim(),
        'description': _aboutCtrl.text.trim(),
        'category': _selectedIndustry ?? '',
        'industry': _selectedIndustry ?? '',
        'location': _locationCtrl.text.trim(),
        'website': _websiteCtrl.text.trim(),
        'logoUrl': logoUrl,
        'coverImageUrl': coverUrl,
        'isAlumni': role == 'ALUMNI',
        'isStudent': role == 'STUDENT',
        'ownerId': user?.id ?? '',
        'ownerName': user?.name ?? '',
        'ownerPhotoUrl': user?.photoURL ?? '',
        'ownerRole': user?.role ?? '',
        'ownerVerified': user?.isVerified ?? false,
        'collaborators': [user?.id ?? ''],
        'isVerified': false,
        'viewCount': 0,
        'collaborationCount': 0,
        'metadata': {
          'founderName': _founderCtrl.text.trim(),
          'domain': _selectedDomain ?? '',
          'industry': _selectedIndustry ?? '',
          'tagline': _taglineCtrl.text.trim(),
          'vision': _visionCtrl.text.trim(),
          'stage': _stage ?? '',
          'establishmentYear': _estYear ?? DateTime.now().year,
          'aboutCompany': _aboutCtrl.text.trim(),
          'websiteLink': _websiteCtrl.text.trim(),
          'lookingFor': _lookingFor,
          'lookingForRole': _lookingFor.join(', '),
          'numberOfEmployees': _employeeCount ?? '',
          'teamSize': _employeeCount ?? '',
          'contactEmail': _emailCtrl.text.trim(),
          'ownerPhotoUrl': user?.photoURL ?? '',
          'ownerRole': user?.role ?? '',
          'ownerVerified': user?.isVerified ?? false,
        },
      };

      final ok = await _businessCtrl.createBusiness(data);
      if (!mounted) return;

      if (ok) {
        if (Get.isRegistered<ExploreController>()) {
          await Get.find<ExploreController>().loadBusinesses(forceRefresh: true);
        }
        Get.back(result: true);
        Get.snackbar(
          'Business Created!',
          'Your listing is now live in Explore.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.primarySurface,
          colorText: AppColors.primary,
        );
      } else {
        Get.snackbar(
          'Error',
          _businessCtrl.lastErrorMessage.value ?? 'Failed to create business',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String get _stepTitle => switch (_step) {
        1 => 'Basics',
        2 => 'Your Story',
        _ => 'Connect',
      };

  String get _stepSubtitle => switch (_step) {
        1 => 'Tell us about your business',
        2 => 'Share your vision and journey',
        _ => 'Who are you looking for?',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceMuted,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary, size: 20),
          onPressed: () {
            if (_step > 1) {
              setState(() => _step--);
            } else {
              Get.back();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Business',
              style: AppTextStyles.style(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              "Let's get your business setup in a few simple steps",
              style: AppTextStyles.style(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: List.generate(
                3,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: i + 1 == _step ? 20 : 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 4),
                  decoration: BoxDecoration(
                    color: i + 1 == _step
                        ? AppColors.primary
                        : i + 1 < _step
                            ? AppColors.primaryLight
                            : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Step $_step of 3',
                    style: AppTextStyles.style(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _stepTitle,
                      style: AppTextStyles.style(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      _stepSubtitle,
                      style: AppTextStyles.style(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: _step == 1
                  ? _buildStep1()
                  : _step == 2
                      ? _buildStep2()
                      : _buildStep3(),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFFFF8A4C)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              if (_step == 1) {
                                setState(() => _showErrors = true);
                                if (!_step1Valid()) {
                                  Get.snackbar(
                                    'Missing fields',
                                    'Please fill all required fields',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  return;
                                }
                                setState(() {
                                  _showErrors = false;
                                  _step = 2;
                                });
                              } else if (_step == 2) {
                                setState(() => _showErrors = true);
                                if (!_step2Valid()) {
                                  Get.snackbar(
                                    'Missing fields',
                                    'Please add a tagline and select stage',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  return;
                                }
                                setState(() {
                                  _showErrors = false;
                                  _step = 3;
                                });
                              } else {
                                _submit();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(_step < 3
                              ? Icons.arrow_forward_rounded
                              : Icons.check_rounded),
                      label: Text(
                        _isSubmitting
                            ? 'Creating...'
                            : _step < 3
                                ? 'Next'
                                : 'Submit',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline,
                        size: 11, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Your information is secure and encrypted.',
                      style: AppTextStyles.style(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
