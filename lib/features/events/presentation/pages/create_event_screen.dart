import 'dart:io';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/events/presentation/controllers/event_controller.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key, this.eventId});

  final String? eventId;

  bool get isEdit => eventId != null && eventId!.isNotEmpty;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _ctrl    = Get.find<EventController>();
  final _navCtrl = Get.find<NavigationController>();

  int  _step = 1;
  bool _isSubmitting = false;
  bool _showErrors = false;
  bool _isLoadingEvent = false;
  String? _existingBannerUrl;

  // ── Step 1 ────────────────────────────────────────────────
  final _titleCtrl    = TextEditingController();
  final _descCtrl     = TextEditingController();
  File? _bannerFile;
  String _eventType   = 'offline';
  DateTime? _eventDate;
  TimeOfDay? _eventTime;
  final _venueCtrl    = TextEditingController();
  final _virtualCtrl  = TextEditingController();
  bool _useVirtualLink = false;
  final List<int> _selectedCategoryIds = [];

  // ── Step 2 ────────────────────────────────────────────────
  final _whyAttendCtrl   = TextEditingController();
  final List<String> _highlights = [];
  final _highlightInput  = TextEditingController();
  final _prizeCtrl       = TextEditingController();
  final _regLimitCtrl    = TextEditingController();
  DateTime? _regDeadline;
  final _contactCtrl     = TextEditingController();
  final _contactEmailCtrl = TextEditingController();

  // ── Step 3 ────────────────────────────────────────────────
  final List<Map<String, String>> _organizers = [];
  final List<Map<String, String>> _speakers   = [];
  final _websiteCtrl   = TextEditingController();
  final _instagramCtrl = TextEditingController();
  String _visibility   = 'public';
  bool   _allowChat    = true;
  bool   _allowTeams   = false;
  final _notesCtrl     = TextEditingController();

  static const _highlightSuggestions = [
    'Networking', 'Workshops', 'Hackathon', 'Certificates',
    'Startup Showcase', 'Food Included', 'Prize Money',
    'Alumni Interaction', 'Industry Speakers', 'Free Entry',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      _loadForEdit();
    } else {
      _ctrl.fetchCategories();
      final user = _navCtrl.currentUser.value;
      if (user != null) {
        _organizers.add({
          'userId': user.id,
          'name':   user.name,
          'photo':  user.photoURL,
          'role':   'host',
        });
      }
    }
  }

  Future<void> _loadForEdit() async {
    setState(() => _isLoadingEvent = true);
    await Future.wait([
      _ctrl.fetchCategories(),
      _ctrl.fetchEventById(widget.eventId!),
    ]);
    final event = _ctrl.selectedEvent.value;
    if (event == null || !mounted) {
      setState(() => _isLoadingEvent = false);
      Get.snackbar('Error', 'Could not load event', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    _titleCtrl.text = event.title;
    _descCtrl.text = event.shortDescription;
    _whyAttendCtrl.text = event.description;
    _existingBannerUrl = event.bannerUrl;
    _eventType = event.eventType;
    _eventDate = event.eventDate;
    _eventTime = TimeOfDay.fromDateTime(event.eventDate);
    _useVirtualLink = event.virtualLink.isNotEmpty;
    _venueCtrl.text = event.venue;
    _virtualCtrl.text = event.virtualLink;
    _prizeCtrl.text = event.prizePool > 0 ? '${event.prizePool}' : '';
    _regLimitCtrl.text =
        event.registrationLimit > 0 ? '${event.registrationLimit}' : '';
    _regDeadline = event.registrationDeadline;
    _contactCtrl.text = event.contactPerson;
    _contactEmailCtrl.text = event.contactEmail;
    _highlights
      ..clear()
      ..addAll(event.highlights);
    _notesCtrl.text = event.additionalNotes;
    _visibility = event.visibility;
    _allowChat = event.allowChat;
    _allowTeams = event.allowTeamMatching;
    _websiteCtrl.text = event.websiteUrl;
    _instagramCtrl.text = event.instagramUrl;
    _selectedCategoryIds
      ..clear()
      ..addAll(event.categories.map((c) => c.id));
    _organizers
      ..clear()
      ..addAll(event.organizers.map((o) => {
            'userId': o.userId,
            'name': o.name,
            'photo': o.photoUrl,
            'role': o.role,
          }));
    if (_organizers.isEmpty) {
      final user = _navCtrl.currentUser.value;
      if (user != null) {
        _organizers.add({
          'userId': user.id,
          'name': user.name,
          'photo': user.photoURL,
          'role': 'host',
        });
      }
    }
    _speakers
      ..clear()
      ..addAll(event.speakers.map((s) => {
            'userId': s.userId,
            'name': s.name,
            'photo': s.photoUrl,
            'bio': s.bio,
            'topic': s.topic,
          }));

    setState(() => _isLoadingEvent = false);
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose();
    _venueCtrl.dispose(); _virtualCtrl.dispose();
    _whyAttendCtrl.dispose(); _highlightInput.dispose();
    _prizeCtrl.dispose(); _regLimitCtrl.dispose();
    _contactCtrl.dispose(); _contactEmailCtrl.dispose();
    _websiteCtrl.dispose(); _instagramCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // ── Banner pick ───────────────────────────────────────────
  Future<void> _pickBanner() async {
    final p = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200, maxHeight: 675, imageQuality: 85,
    );
    if (p != null) setState(() => _bannerFile = File(p.path));
  }

  // ── Date + Time pickers ───────────────────────────────────
  Future<void> _pickDate({required bool isDeadline}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (c, child) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    if (!isDeadline) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (c, child) => Theme(
          data: Theme.of(c).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        ),
      );
      setState(() {
        _eventDate = picked;
        _eventTime = time;
      });
    } else {
      setState(() => _regDeadline = picked);
    }
  }

  // ── Validation ────────────────────────────────────────────
  bool _step1Valid() =>
      _titleCtrl.text.trim().length >= 3 &&
      _descCtrl.text.trim().isNotEmpty &&
      _selectedCategoryIds.isNotEmpty &&
      _eventDate != null &&
      (_useVirtualLink
          ? _virtualCtrl.text.trim().isNotEmpty
          : _venueCtrl.text.trim().isNotEmpty);

  bool _step2Valid() =>
      _whyAttendCtrl.text.trim().isNotEmpty &&
      _contactCtrl.text.trim().isNotEmpty &&
      _contactEmailCtrl.text.trim().isNotEmpty;

  // ── Submit ────────────────────────────────────────────────
  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      String? bannerUrl;
      if (_bannerFile != null) {
        bannerUrl = await GlobalUploadService()
            .uploadImage(_bannerFile!.path);
      }

      DateTime? fullDate;
      if (_eventDate != null) {
        final t = _eventTime ?? const TimeOfDay(hour: 10, minute: 0);
        fullDate = DateTime(
          _eventDate!.year, _eventDate!.month, _eventDate!.day,
          t.hour, t.minute,
        );
      }

      final data = <String, dynamic>{
        'title': _titleCtrl.text.trim(),
        'shortDescription': _descCtrl.text.trim(),
        'description': _whyAttendCtrl.text.trim(),
        'bannerUrl': bannerUrl ?? _existingBannerUrl,
        'eventType': _eventType,
        'eventDate': fullDate?.toIso8601String(),
        'venue': _useVirtualLink ? '' : _venueCtrl.text.trim(),
        'virtualLink': _useVirtualLink ? _virtualCtrl.text.trim() : '',
        'prizePool': int.tryParse(_prizeCtrl.text) ?? 0,
        'registrationLimit': int.tryParse(_regLimitCtrl.text) ?? 0,
        'registrationDeadline': _regDeadline?.toIso8601String(),
        'contactPerson': _contactCtrl.text.trim(),
        'contactEmail': _contactEmailCtrl.text.trim(),
        'highlights': _highlights,
        'additionalNotes': _notesCtrl.text.trim(),
        'visibility': _visibility,
        'allowChat': _allowChat,
        'allowTeamMatching': _allowTeams,
        'websiteUrl': _websiteCtrl.text.trim(),
        'instagramUrl': _instagramCtrl.text.trim(),
        'categoryIds': _selectedCategoryIds,
      };
      if (!widget.isEdit) {
        data['organizerIds'] = _organizers
            .where((o) => o['userId'] != _navCtrl.currentUser.value?.id)
            .map((o) => {'userId': o['userId'], 'role': o['role']})
            .toList();
        data['speakerIds'] = _speakers
            .map((s) => {
                  'userId': s['userId'],
                  'bio': s['bio'],
                  'topic': s['topic'],
                })
            .toList();
      }

      final ok = widget.isEdit
          ? await _ctrl.updateEvent(widget.eventId!, data)
          : await _ctrl.createEvent(data);
      if (ok) {
        Get.back(result: true);
        Get.snackbar(
          widget.isEdit ? 'Event updated' : '🎉 Event submitted!',
          widget.isEdit
              ? 'Your changes have been saved and sent for review.'
              : 'Your event is under review and will go live once approved.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.primarySurface,
          colorText: AppColors.primary,
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar('Error',
            _ctrl.lastError.value ?? 'Failed to create event',
            snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Reusable field ────────────────────────────────────────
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
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(label, style: AppTextStyles.style(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            )),
            if (required) Text(' *', style: AppTextStyles.style(
                fontSize: 13, color: AppColors.error)),
          ]),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            minLines: minLines, maxLines: maxLines,
            maxLength: maxLength, keyboardType: keyboardType,
            style: AppTextStyles.style(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.style(
                  fontSize: 13, color: AppColors.textSecondary),
              prefixIcon: Icon(icon, size: 18,
                  color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.surfaceMuted,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 14),
              counterText: '',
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
                borderSide: const BorderSide(
                    color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── STEP 1 ────────────────────────────────────────────────
  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner
        _sectionHeader('Event Name *', Iconsax.document_text),
        _field(ctrl: _titleCtrl, label: 'Event Name',
            hint: 'Enter event name', icon: Iconsax.document_text,
            maxLength: 80, required: true),

        _field(ctrl: _descCtrl, label: 'Short Description',
            hint: 'Describe your event in a few lines',
            icon: Iconsax.note_text, minLines: 3, maxLines: 5,
            maxLength: 160, required: true),

        // Banner upload
        _sectionLabel('Event Banner / Cover Image *'),
        GestureDetector(
          onTap: _pickBanner,
          child: Container(
            height: 140,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (_bannerFile != null ||
                        (_existingBannerUrl?.isNotEmpty ?? false))
                    ? AppColors.primary
                    : AppColors.border,
              ),
              image: _bannerFile != null
                  ? DecorationImage(
                      image: FileImage(_bannerFile!),
                      fit: BoxFit.cover,
                    )
                  : (_existingBannerUrl?.isNotEmpty ?? false)
                      ? DecorationImage(
                          image: cachedNetworkImageProvider(_existingBannerUrl!)!,
                          fit: BoxFit.cover,
                        )
                      : null,
            ),
            child: (_bannerFile == null &&
                    !(_existingBannerUrl?.isNotEmpty ?? false))
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Iconsax.image, size: 32,
                          color: AppColors.textSecondary),
                      const SizedBox(height: 8),
                      Text('Upload Banner',
                        style: AppTextStyles.style(
                          fontSize: 14, fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        )),
                      Text('Recommended 16:9 • Max 5MB',
                        style: AppTextStyles.style(
                            fontSize: 11,
                            color: AppColors.textSecondary)),
                    ],
                  )
                : const Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.edit_rounded,
                            size: 14, color: Colors.white),
                      ),
                    ),
                  ),
          ),
        ),

        const SizedBox(height: 16),

        // Event type
        _sectionLabel('Event Type *'),
        Row(children: ['offline', 'online', 'hybrid'].map((type) {
          final selected = _eventType == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _eventType = type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(
                    right: type == 'hybrid' ? 0 : 8),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      type == 'offline'
                          ? Iconsax.location
                          : type == 'online'
                              ? Icons.videocam_outlined
                              : Icons.device_hub_rounded,
                      size: 18,
                      color: selected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type[0].toUpperCase() + type.substring(1),
                      style: AppTextStyles.style(
                        fontSize: 12, fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : AppColors.textSecondary,
                      )),
                  ],
                ),
              ),
            ),
          );
        }).toList()),

        const SizedBox(height: 16),

        // Date + Time
        _sectionLabel('Date & Time *'),
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _pickDate(isDeadline: false),
              child: _tappableDisplay(
                icon: Iconsax.calendar,
                value: _eventDate != null
                    ? DateFormat('MMM d, yyyy').format(_eventDate!)
                    : '',
                hint: 'Select date',
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => _pickDate(isDeadline: false),
              child: _tappableDisplay(
                icon: Iconsax.clock,
                value: _eventTime != null
                    ? _eventTime!.format(context)
                    : '',
                hint: 'Select time',
              ),
            ),
          ),
        ]),

        const SizedBox(height: 16),

        // Venue / virtual
        _sectionLabel('Venue / Location *'),
        if (!_useVirtualLink)
          _field(ctrl: _venueCtrl, label: 'Venue',
              hint: 'Enter venue / location',
              icon: Iconsax.location, required: true),
        if (_useVirtualLink)
          _field(ctrl: _virtualCtrl, label: 'Virtual Link',
              hint: 'https://meet.google.com/...',
              icon: Icons.link_rounded,
              keyboardType: TextInputType.url, required: true),
        Row(children: [
          Checkbox(
            value: _useVirtualLink,
            activeColor: AppColors.primary,
            onChanged: (v) =>
                setState(() => _useVirtualLink = v ?? false),
          ),
          Text('Use virtual event link instead',
            style: AppTextStyles.style(
                fontSize: 13, color: AppColors.textSecondary)),
        ]),

        const SizedBox(height: 8),

        // Categories
        _sectionLabel('Category * (select all that apply)'),
        Obx(() {
          if (_ctrl.isCategoryLoading.value && _ctrl.categories.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Loading categories...',
                    style: AppTextStyles.style(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          final cats = _ctrl.categories;
          if (cats.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Could not load categories.',
                    style: AppTextStyles.style(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: _ctrl.fetchCategories,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: cats.map((cat) {
                final selected = _selectedCategoryIds.contains(cat.id);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (selected) {
                      _selectedCategoryIds.remove(cat.id);
                    } else {
                      _selectedCategoryIds.add(cat.id);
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
                          ? cat.flutterColor
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? cat.flutterColor
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat.iconData,
                          size: 14,
                          color: selected
                              ? Colors.white
                              : cat.flutterColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat.name,
                          style: AppTextStyles.style(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }),
        if (_showErrors && _selectedCategoryIds.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('Please select at least one category',
              style: AppTextStyles.style(
                  fontSize: 11, color: AppColors.error)),
          ),
      ],
    );
  }

  // ── STEP 2 ────────────────────────────────────────────────
  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(
          ctrl: _whyAttendCtrl,
          label: 'Why should people attend?',
          hint: 'Highlight the key benefits of your event',
          icon: Iconsax.star,
          minLines: 4, maxLines: 6,
          maxLength: 300, required: true,
        ),

        // Highlights
        _sectionLabel('Event Highlights (Max 6)'),
        if (_highlights.isNotEmpty) ...[
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _highlights.map((h) => InputChip(
              label: Text(h,
                style: AppTextStyles.style(
                    fontSize: 12, color: AppColors.primary)),
              backgroundColor: AppColors.primarySurface,
              side: BorderSide(color: AppColors.border),
              deleteIconColor: AppColors.textSecondary,
              onDeleted: () => setState(() => _highlights.remove(h)),
            )).toList(),
          ),
          const SizedBox(height: 8),
        ],
        // Suggestions
        if (_highlights.length < 6) ...[
          Wrap(
            spacing: 6, runSpacing: 6,
            children: _highlightSuggestions
                .where((s) => !_highlights.contains(s))
                .take(6)
                .map((s) => GestureDetector(
                  onTap: () {
                    if (_highlights.length < 6) {
                      setState(() => _highlights.add(s));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 12,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(s, style: AppTextStyles.style(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                )).toList(),
          ),
          const SizedBox(height: 8),
          // Custom highlight input
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _highlightInput,
                style: AppTextStyles.style(fontSize: 13),
                decoration: InputDecoration(
                  hintText: '+ Add custom highlight',
                  hintStyle: AppTextStyles.style(
                      fontSize: 12,
                      color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.surfaceMuted,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: AppColors.primary),
                  ),
                ),
                onFieldSubmitted: (v) {
                  if (v.trim().isNotEmpty && _highlights.length < 6) {
                    setState(() {
                      _highlights.add(v.trim());
                      _highlightInput.clear();
                    });
                  }
                },
              ),
            ),
          ]),
        ],

        const SizedBox(height: 16),

        // Prize + Reg limit
        Row(children: [
          Expanded(
            child: _field(
              ctrl: _prizeCtrl, label: 'Prize Pool (₹)',
              hint: 'e.g. 50000', icon: Icons.emoji_events_outlined,
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _field(
              ctrl: _regLimitCtrl, label: 'Registration Limit',
              hint: 'e.g. 200', icon: Iconsax.people,
              keyboardType: TextInputType.number,
            ),
          ),
        ]),

        // Reg deadline
        _sectionLabel('Registration Deadline (optional)'),
        GestureDetector(
          onTap: () => _pickDate(isDeadline: true),
          child: _tappableDisplay(
            icon: Iconsax.calendar,
            value: _regDeadline != null
                ? DateFormat('MMM d, yyyy').format(_regDeadline!)
                : '',
            hint: 'Select deadline',
          ),
        ),

        const SizedBox(height: 16),

        _field(ctrl: _contactCtrl, label: 'Contact Person',
            hint: 'Enter full name', icon: Iconsax.user, required: true),
        _field(ctrl: _contactEmailCtrl, label: 'Contact Email',
            hint: 'Enter email address', icon: Iconsax.message,
            keyboardType: TextInputType.emailAddress, required: true),
      ],
    );
  }

  // ── STEP 3 ────────────────────────────────────────────────
  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Organizers
        _sectionLabel('Organizers / Hosts *'),
        ..._organizers.map((o) => _personTile(
          name: o['name'] ?? '',
          photo: o['photo'] ?? '',
          subtitle: o['role'] ?? 'organizer',
          badge: o['role'] == 'host' ? 'Host' : null,
          isVerified: true,
          onRemove: o['role'] == 'host'
              ? null
              : () => setState(() => _organizers.remove(o)),
        )),
        TextButton.icon(
          onPressed: _addOrganizer,
          icon: const Icon(Icons.add, size: 16),
          label: const Text('+ Add Organizer'),
          style: TextButton.styleFrom(
              foregroundColor: AppColors.primary),
        ),

        const SizedBox(height: 8),

        // Speakers
        _sectionLabel('Speakers (optional)'),
        ..._speakers.map((s) => _personTile(
          name: s['name'] ?? '',
          photo: s['photo'] ?? '',
          subtitle: s['topic']?.isNotEmpty == true
              ? s['topic']!
              : 'Speaker',
          onRemove: () => setState(() => _speakers.remove(s)),
        )),
        TextButton.icon(
          onPressed: _addSpeaker,
          icon: const Icon(Icons.add, size: 16),
          label: const Text('+ Add Speaker'),
          style: TextButton.styleFrom(
              foregroundColor: AppColors.primary),
        ),

        const SizedBox(height: 8),

        // Social links
        _sectionLabel('Social Links (optional)'),
        _field(ctrl: _websiteCtrl, label: 'Website',
            hint: 'https://...', icon: Icons.link_rounded,
            keyboardType: TextInputType.url),
        _field(ctrl: _instagramCtrl, label: 'Instagram',
            hint: '@yourhandle', icon: Icons.camera_alt_outlined),

        // Visibility
        _sectionLabel('Visibility *'),
        Row(children: [
          Expanded(child: _toggleChip(
            label: 'Public',
            desc: 'Anyone on Origin',
            selected: _visibility == 'public',
            onTap: () => setState(() => _visibility = 'public'),
          )),
          const SizedBox(width: 10),
          Expanded(child: _toggleChip(
            label: 'MNIT Only',
            desc: 'Only MNIT users',
            selected: _visibility == 'mnit_only',
            onTap: () => setState(() => _visibility = 'mnit_only'),
          )),
        ]),

        const SizedBox(height: 16),

        // Toggles
        _switchTile(
          title: 'Allow Event Chat?',
          subtitle: 'Enable discussion for this event',
          value: _allowChat,
          onChanged: (v) => setState(() => _allowChat = v),
        ),
        _switchTile(
          title: 'Allow Team Matching?',
          subtitle: 'Let attendees find teammates',
          value: _allowTeams,
          onChanged: (v) => setState(() => _allowTeams = v),
        ),

        const SizedBox(height: 8),

        _field(ctrl: _notesCtrl, label: 'Additional Notes (optional)',
            hint: 'Any special instructions or notes...',
            icon: Iconsax.note, minLines: 3, maxLines: 5,
            maxLength: 200),
      ],
    );
  }

  // ── Add organizer/speaker from user search ────────────────
  Future<void> _addOrganizer() async {
    final result = await _showUserSearch();
    if (result != null) {
      setState(() => _organizers.add({
        'userId': result['id'] as String,
        'name':   result['name'] as String,
        'photo':  result['photo'] as String? ?? '',
        'role':   'organizer',
      }));
    }
  }

  Future<void> _addSpeaker() async {
    final result = await _showUserSearch();
    if (result != null) {
      final topic = await _askText('Speaker Topic', 'What will they speak about?');
      setState(() => _speakers.add({
        'userId': result['id'] as String,
        'name':   result['name'] as String,
        'photo':  result['photo'] as String? ?? '',
        'bio':    '',
        'topic':  topic,
      }));
    }
  }

  Future<Map<String, dynamic>?> _showUserSearch() async {
    // Reuse the existing connection user search dialog pattern
    // This searches Origin users — find the existing search widget
    // in ConnectionScreen and reuse it here as a dialog.
    // For now show a simple dialog until search is wired:
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Search Users',
          style: AppTextStyles.style(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          )),
        content: Text(
          'User search will be wired to the existing connection '
          'search in ConnectionScreen.',
          style: AppTextStyles.style(
              fontSize: 13, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<String> _askText(String title, String hint) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl,
            decoration: InputDecoration(hintText: hint)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    return ctrl.text.trim();
  }

  // ── Reusable sub-widgets ──────────────────────────────────
  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: AppTextStyles.style(
      fontSize: 13, fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    )),
  );

  Widget _sectionHeader(String text, IconData icon) =>
      const SizedBox.shrink();

  Widget _tappableDisplay({
    required IconData icon,
    required String value,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value.isNotEmpty ? AppColors.primary : AppColors.border,
          width: value.isNotEmpty ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(value.isNotEmpty ? value : hint,
            style: AppTextStyles.style(
              fontSize: 14,
              color: value.isNotEmpty
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            )),
        ],
      ),
    );
  }

  Widget _personTile({
    required String name,
    required String photo,
    required String subtitle,
    String? badge,
    bool isVerified = false,
    VoidCallback? onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primarySurface,
            backgroundImage:
                photo.isNotEmpty ? cachedNetworkImageProvider(photo) : null,
            child: photo.isEmpty
                ? Text(name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: AppTextStyles.style(
                        fontSize: 14, color: AppColors.primary))
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(name, style: AppTextStyles.style(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  )),
                  if (badge != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(badge, style: AppTextStyles.style(
                          fontSize: 9, color: AppColors.primary,
                          fontWeight: FontWeight.w700)),
                    ),
                  ],
                  if (isVerified) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.verified_rounded,
                        size: 13, color: AppColors.success),
                  ],
                ]),
                Text(subtitle, style: AppTextStyles.style(
                    fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              icon: Icon(Icons.delete_outline,
                  color: AppColors.error, size: 18),
              onPressed: onRemove,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }

  Widget _toggleChip({
    required String label,
    required String desc,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySurface : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 16, color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(label, style: AppTextStyles.style(
                fontSize: 13, fontWeight: FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              )),
            ]),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Text(desc, style: AppTextStyles.style(
                  fontSize: 10, color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required void Function(bool) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.style(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                )),
                Text(subtitle, style: AppTextStyles.style(
                    fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  // ── Step labels ───────────────────────────────────────────
  String get _stepTitle => switch (_step) {
    1 => 'Basic Details',
    2 => 'Event Experience',
    _ => 'Community & Publish',
  };

  String get _stepSubtitle => switch (_step) {
    1 => "Let's start with the basics of your event.",
    2 => 'Tell people why they should attend.',
    _ => 'Add people, links and publish your event.',
  };

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceMuted,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: () {
            if (_step > 1) {
              setState(() => _step--);
            } else {
              Get.back();
            }
          },
        ),
        title: Text(
          widget.isEdit ? 'Edit Event' : 'Create Event',
          style: AppTextStyles.style(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoadingEvent
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Progress bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Row(
              children: [
                Text('Step $_step of 3',
                  style: AppTextStyles.style(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  )),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _step / 3,
                      backgroundColor: AppColors.border,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      minHeight: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Step title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_stepTitle, style: AppTextStyles.style(
                  fontSize: 22, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                )),
                const SizedBox(height: 4),
                Text(_stepSubtitle, style: AppTextStyles.style(
                    fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Step content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: _step == 1
                  ? _buildStep1()
                  : _step == 2
                      ? _buildStep2()
                      : _buildStep3(),
            ),
          ),

          // Bottom buttons
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    if (_step > 1)
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step--),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: BorderSide(color: AppColors.border),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Back'),
                        ),
                      ),
                    if (_step > 1) const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                if (_step < 3) {
                                  setState(() => _showErrors = true);
                                  if (_step == 1 && !_step1Valid()) {
                                    Get.snackbar('Missing fields',
                                        'Please fill all required fields',
                                        snackPosition: SnackPosition.BOTTOM);
                                    return;
                                  }
                                  if (_step == 2 && !_step2Valid()) {
                                    Get.snackbar('Missing fields',
                                        'Please fill contact details',
                                        snackPosition: SnackPosition.BOTTOM);
                                    return;
                                  }
                                  setState(() {
                                    _showErrors = false;
                                    _step++;
                                  });
                                } else {
                                  _submit();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(
                                _step < 3
                                    ? 'Continue'
                                    : (widget.isEdit
                                        ? 'Save Changes'
                                        : 'Publish Event'),
                                style: AppTextStyles.style(
                                  fontSize: 15, fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                )),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text('Save as draft',
                    style: AppTextStyles.style(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
