import 'package:flutter/material.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_upload_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

/// Step 4 of 4: Optional driver's license photo upload.
/// Passengers can skip this step and finish registration directly.
class SignupLicenseScreen extends StatefulWidget {
  const SignupLicenseScreen({
    super.key,
    required this.signupData,
  });

  final SignupData signupData;

  @override
  State<SignupLicenseScreen> createState() => _SignupLicenseScreenState();
}

class _SignupLicenseScreenState extends State<SignupLicenseScreen> {
  String? _frontPhotoPath;
  String? _backPhotoPath;

  @override
  void initState() {
    super.initState();
    _frontPhotoPath = widget.signupData.licenseFrontPath;
    _backPhotoPath = widget.signupData.licenseBackPath;
  }

  void _saveToData({bool skipped = false}) {
    widget.signupData.licenseFrontPath = _frontPhotoPath;
    widget.signupData.licenseBackPath = _backPhotoPath;
    widget.signupData.skippedLicense = skipped;
  }

  void _goToSuccess({required bool skipped}) {
    _saveToData(skipped: skipped);
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/signup/success',
      (route) => false,
      arguments: widget.signupData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canFinish = _frontPhotoPath != null && _frontPhotoPath!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            _saveToData(skipped: widget.signupData.skippedLicense);
            Navigator.pop(context);
          },
          tooltip: 'Back',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.horizontalPadding,
              vertical: 12,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxFormWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgressBar(currentStep: 4),
                  const SizedBox(height: 24),
                  Text(
                    "Driver's License",
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload your driver\'s license if you plan to post rides. The back photo is optional.',
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: AppColors.textHint,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // License Front Photo (required to finish without skipping)
                  ImageUploadCard(
                    title: 'License Front Photo',
                    subtitle: 'Tap to take a photo or choose from gallery',
                    imagePath: _frontPhotoPath,
                    onImageSelected: (path) {
                      setState(() {
                        _frontPhotoPath = path;
                      });
                      _saveToData(skipped: false);
                    },
                  ),
                  const SizedBox(height: 16),

                  // License Back Photo (optional)
                  ImageUploadCard(
                    title: 'License Back Photo (Optional)',
                    subtitle: 'Tap to take a photo or choose from gallery',
                    imagePath: _backPhotoPath,
                    onImageSelected: (path) {
                      setState(() {
                        _backPhotoPath = path;
                      });
                      _saveToData(skipped: false);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Privacy note
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.softSurface,
                      borderRadius: BorderRadius.circular(
                        AppTheme.borderRadius,
                      ),
                      border: Border.all(
                        color: AppColors.accent,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your documents are used only for verification and are never shown to other users',
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Finish button (disabled until front photo is added)
                  PrimaryButton(
                    text: 'Finish',
                    onPressed:
                        canFinish ? () => _goToSuccess(skipped: false) : null,
                  ),
                  const SizedBox(height: 12),

                  // Skip option for passengers
                  Center(
                    child: TextButton(
                      onPressed: () => _goToSuccess(skipped: true),
                      child: const Text(
                        "Skip, I'll only ride as a passenger",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
