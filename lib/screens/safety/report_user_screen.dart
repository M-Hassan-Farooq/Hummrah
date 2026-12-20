import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/primary_button.dart';

/// Screen to report a user for a safety or policy violation.
class ReportUserScreen extends StatefulWidget {
  const ReportUserScreen({
    super.key,
    required this.reportedUser,
  });

  final User reportedUser;

  @override
  State<ReportUserScreen> createState() => _ReportUserScreenState();
}

class _ReportUserScreenState extends State<ReportUserScreen> {
  static const List<String> _reasons = [
    'Harassment',
    'Unsafe driving',
    'Fake profile',
    'Spam',
    'Other',
  ];

  String _selectedReason = _reasons.first;
  final _detailsController = TextEditingController();

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<ProfileRepository>().reportUser(
          reportedUserId: widget.reportedUser.id,
          reason: _selectedReason,
          details: _detailsController.text.trim(),
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Report submitted against ${widget.reportedUser.name}. Thank you for keeping RideShare safe.',
          ),
        ),
      );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report User',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 16,
          ),
          children: [
            Text(
              'Why are you reporting ${widget.reportedUser.name}?',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ..._reasons.map(
              (reason) {
                final isSelected = _selectedReason == reason;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: AppColors.softSurface,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      onTap: () => setState(() => _selectedReason = reason),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.accent,
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textHint,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              reason,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _detailsController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Additional Details (Optional)',
                hintText: 'Tell us what happened...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              text: 'Submit Report',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
