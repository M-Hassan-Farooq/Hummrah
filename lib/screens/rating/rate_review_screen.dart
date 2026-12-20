import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/rating_stars.dart';

/// Lets a user rate and review a driver or passenger after a completed ride.
class RateReviewScreen extends StatefulWidget {
  const RateReviewScreen({
    super.key,
    required this.rideId,
    required this.targetUser,
    required this.routeTitle,
  });

  final String rideId;
  final User targetUser;
  final String routeTitle;

  @override
  State<RateReviewScreen> createState() => _RateReviewScreenState();
}

class _RateReviewScreenState extends State<RateReviewScreen> {
  static const List<String> _quickTags = [
    'Punctual',
    'Safe driving',
    'Friendly',
    'Clean car',
    'Good conversation',
  ];

  int _selectedRating = 0;
  final Set<String> _selectedTags = {};
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  bool get _isDirty =>
      _selectedRating > 0 ||
      _selectedTags.isNotEmpty ||
      _commentController.text.trim().isNotEmpty;

  Future<void> _handleBack() async {
    if (_isDirty) {
      final discard = await ConfirmDialog.confirmDiscard(context);
      if (!discard || !mounted) return;
    }
    Navigator.pop(context);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_selectedRating == 0) {
      AppSnackbar.showError(context, 'Please select a star rating first.');
      return;
    }

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (!mounted) return;

    final profileRepo = context.read<ProfileRepository>();
    final rideRepo = context.read<RideRepository>();

    final error = profileRepo.submitReview(
      rideId: widget.rideId,
      targetUserId: widget.targetUser.id,
      rating: _selectedRating,
      tags: _selectedTags.toList(),
      comment: _commentController.text.trim(),
    );

    setState(() => _isSubmitting = false);
    if (error != null) {
      AppSnackbar.showError(context, error);
      return;
    }

    // Keep current user rating synced if applicable.
    final updatedMe = profileRepo.currentUser;
    rideRepo.updateCurrentUser(updatedMe);

    AppSnackbar.showSuccess(
      context,
      'Thanks for rating ${widget.targetUser.name}!',
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();
    final alreadyRated = profileRepo.hasRated(
      rideId: widget.rideId,
      targetUserId: widget.targetUser.id,
    );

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
            'Rate & Review',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: DismissKeyboard(
          child: SafeArea(
            child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.horizontalPadding,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Target user card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(color: AppColors.accent),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        widget.targetUser.name.isNotEmpty
                            ? widget.targetUser.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.onPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.targetUser.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.routeTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (alreadyRated)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.softSurface,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: AppColors.primary),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'You have already submitted a review for this person on this ride.',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                const Text(
                  'How was your experience?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: RatingStars(
                    rating: _selectedRating.toDouble(),
                    size: 40,
                    onChanged: (value) {
                      setState(() => _selectedRating = value);
                    },
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Quick tags',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickTags.map((tag) {
                    final selected = _selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.softSurface,
                      checkmarkColor: AppColors.onPrimary,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.onPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.accent,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                      onSelected: (isSelected) {
                        setState(() {
                          if (isSelected) {
                            _selectedTags.add(tag);
                          } else {
                            _selectedTags.remove(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Comment (Optional)',
                    hintText: 'Share a short note about the ride...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppTheme.space24),

                PrimaryButton(
                  text: 'Submit Review',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
    ),
    );
  }
}
