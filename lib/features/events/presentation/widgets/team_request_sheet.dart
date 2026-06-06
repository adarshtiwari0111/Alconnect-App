import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/models/event/event_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<bool?> showTeamRequestSheet({
  required BuildContext context,
  required EventModel event,
  required Future<bool> Function(Map<String, dynamic>) onSubmit,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _TeamRequestSheet(event: event, onSubmit: onSubmit),
  );
}

class _TeamRequestSheet extends StatefulWidget {
  const _TeamRequestSheet({required this.event, required this.onSubmit});
  final EventModel event;
  final Future<bool> Function(Map<String, dynamic>) onSubmit;

  @override
  State<_TeamRequestSheet> createState() => _TeamRequestSheetState();
}

class _TeamRequestSheetState extends State<_TeamRequestSheet> {
  bool _isOutsider = false;
  bool _isSubmitting = false;

  // App user path
  String? _targetUserId;
  String? _targetUserName;

  // Outsider path
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _msgCtrl   = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isOutsider) {
      if (_nameCtrl.text.trim().isEmpty ||
          _emailCtrl.text.trim().isEmpty) {
        Get.snackbar('Missing fields',
            'Name and email are required',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }
    } else if (_targetUserId == null) {
      Get.snackbar('Select a user',
          'Please search and select an Origin user',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final data = {
        'isOutsider':    _isOutsider,
        'targetUserId':  _isOutsider ? null : _targetUserId,
        'outsiderName':  _isOutsider ? _nameCtrl.text.trim() : '',
        'outsiderEmail': _isOutsider ? _emailCtrl.text.trim() : '',
        'outsiderPhone': _isOutsider ? _phoneCtrl.text.trim() : '',
        'message':       _msgCtrl.text.trim(),
      };
      final ok = await widget.onSubmit(data);
      if (ok) {
        Navigator.pop(context, true);
        Get.snackbar('Team request sent!',
            'Your teammate request has been sent.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.primarySurface,
            colorText: AppColors.primary);
      } else {
        Get.snackbar('Error', 'Failed to send request',
            snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text('Find a Teammate',
              style: AppTextStyles.style(
                fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              )),
            const SizedBox(height: 4),
            Text('Invite someone to join your team for ${widget.event.title}',
              style: AppTextStyles.style(
                  fontSize: 13, color: AppColors.textSecondary)),

            const SizedBox(height: 20),

            // Toggle: App user vs Outsider
            Row(children: [
              Expanded(child: _typeButton(
                label: 'Origin User',
                subtitle: 'Search from app',
                icon: Icons.people_outline,
                selected: !_isOutsider,
                onTap: () => setState(() => _isOutsider = false),
              )),
              const SizedBox(width: 10),
              Expanded(child: _typeButton(
                label: 'Outsider',
                subtitle: 'Not on Origin',
                icon: Icons.person_add_alt_outlined,
                selected: _isOutsider,
                onTap: () => setState(() => _isOutsider = true),
              )),
            ]),

            const SizedBox(height: 16),

            // Path A: App user
            if (!_isOutsider) ...[
              GestureDetector(
                onTap: () {
                  // TODO: open user search dialog
                  // wire to existing connection user search
                  Get.snackbar('Coming Soon',
                      'User search will be wired here',
                      snackPosition: SnackPosition.BOTTOM);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _targetUserId != null
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search,
                          color: AppColors.textSecondary, size: 18),
                      const SizedBox(width: 10),
                      Text(
                        _targetUserName ?? 'Search Origin users...',
                        style: AppTextStyles.style(
                          fontSize: 14,
                          color: _targetUserId != null
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        )),
                    ],
                  ),
                ),
              ),
            ],

            // Path B: Outsider
            if (_isOutsider) ...[
              _field(_nameCtrl, 'Name *', 'Full name',
                  Icons.person_outline),
              _field(_emailCtrl, 'College Email *',
                  'name@college.ac.in', Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress),
              _field(_phoneCtrl, 'Phone (optional)',
                  '+91 98765 43210', Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
            ],

            const SizedBox(height: 8),

            // Message
            _field(_msgCtrl, 'Message (optional)',
                'Hey! Want to team up for this event?',
                Icons.message_outlined, minLines: 3, maxLines: 5),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Send Request',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeButton({
    required String label,
    required String subtitle,
    required IconData icon,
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18,
                color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.style(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                  )),
                  Text(subtitle, style: AppTextStyles.style(
                      fontSize: 10, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint,
    IconData icon, {
    int minLines = 1,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.style(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          )),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            minLines: minLines, maxLines: maxLines,
            keyboardType: keyboardType,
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
                  horizontal: 12, vertical: 12),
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
                    color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
