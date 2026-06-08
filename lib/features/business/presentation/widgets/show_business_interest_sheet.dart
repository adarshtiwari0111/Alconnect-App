import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/business/presentation/widgets/business_feed_card.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';

/// Bottom sheet for selecting a [BusinessModel.lookingFor] option and optional message.
Future<bool?> showBusinessInterestSheet({
  required BuildContext context,
  required BusinessModel business,
  required List<String> sentInterestTypes,
  required Future<bool> Function(String interestType, String message) onSubmit,
}) {
  final options = business.lookingFor;
  if (options.isEmpty) return Future.value(null);

  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _BusinessInterestSheet(
      business: business,
      options: options,
      sentInterestTypes: sentInterestTypes,
      onSubmit: onSubmit,
    ),
  );
}

class _BusinessInterestSheet extends StatefulWidget {
  const _BusinessInterestSheet({
    required this.business,
    required this.options,
    required this.sentInterestTypes,
    required this.onSubmit,
  });

  final BusinessModel business;
  final List<String> options;
  final List<String> sentInterestTypes;
  final Future<bool> Function(String interestType, String message) onSubmit;

  @override
  State<_BusinessInterestSheet> createState() => _BusinessInterestSheetState();
}

class _BusinessInterestSheetState extends State<_BusinessInterestSheet> {
  String? _selectedType;
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  bool get _allSent =>
      widget.options.every(widget.sentInterestTypes.contains);

  Future<void> _submit() async {
    final type = _selectedType;
    if (type == null || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    final success = await widget.onSubmit(type, _messageController.text.trim());
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Show Interest',
                  style: AppTextStyles.style(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.business.name,
                  style: AppTextStyles.body(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                if (_allSent)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.successBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline,
                            color: AppColors.successText),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'You have already shown interest in everything this business is looking for.',
                            style: AppTextStyles.body(
                              color: AppColors.successText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Text(
                    'What are you interested in?',
                    style: AppTextStyles.style(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.options.map((label) {
                      final sent = widget.sentInterestTypes.contains(label);
                      final selected = _selectedType == label;
                      final (bg, fg, icon) =
                          BusinessFeedCard.chipStyleFor(label);

                      return FilterChip(
                        selected: selected,
                        showCheckmark: false,
                        onSelected: sent
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedType = value ? label : null;
                                });
                              },
                        avatar: Icon(
                          sent ? Icons.check_rounded : icon,
                          size: 16,
                          color: sent ? AppColors.textSecondary : fg,
                        ),
                        label: Text(
                          sent ? '$label · Sent' : label,
                          style: AppTextStyles.style(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sent
                                ? AppColors.textSecondary
                                : (selected ? fg : AppColors.textPrimary),
                          ),
                        ),
                        selectedColor: bg,
                        backgroundColor:
                            sent ? AppColors.surfaceMuted : AppColors.surface,
                        side: BorderSide(
                          color: selected ? fg : AppColors.border,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _messageController,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: InputDecoration(
                      labelText: 'Message (optional)',
                      hintText: 'Tell them why you are interested…',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _selectedType == null || _isSubmitting
                          ? null
                          : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              'Send Interest',
                              style: AppTextStyles.button(
                                color: AppColors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
