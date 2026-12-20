import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/dismiss_keyboard.dart';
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
  bool _isSubmitting = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _handleBack() async {
    if (_detailsController.text.trim().isNotEmpty) {
      final discard = await ConfirmDialog.confirmDiscard(context);
      if (!discard || !mounted) return;
    }
    Navigator.pop(context);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (!mounted) return;

    context.read<ProfileRepository>().reportUser(
          reportedUserId: widget.reportedUser.id,
          reason: _selectedReason,
          details: _detailsController.text.trim(),
        );
    setState(() => _isSubmitting = false);
    AppSnackbar.showSuccess(
      context,
      'Report submitted against ${widget.reportedUser.name}. Thank you for keeping RideShare safe.',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _handleBack,
            tooltip: 'Back',
          ),
          title: const Text(
            'Report User',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: DismissKeyboard(
          child: SafeArea(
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
                  child: Semantics(
                    inMutuallyExclusiveGroup: true,
                    selected: isSelected,
                    label: reason,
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
                  ),
                );
              },
            ),
            const SizedBox(height: AppTheme.space16),
            TextField(
              controller: _detailsController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Additional Details (Optional)',
                hintText: 'Tell us what happened...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppTheme.space24),
            PrimaryButton(
              text: 'Submit Report',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    ),
    ),
    );
  }
}
