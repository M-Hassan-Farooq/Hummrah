import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/image_upload_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

/// Formats a 13-digit Pakistani CNIC automatically as XXXXX-XXXXXXX-X.
class _CnicInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 13 ? digits.substring(0, 13) : digits;

    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 5 || i == 12) {
        buffer.write('-');
      }
      buffer.write(limited[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Step 3 of 4: CNIC number and front/back photo uploads.
class SignupCnicScreen extends StatefulWidget {
  const SignupCnicScreen({
    super.key,
    required this.signupData,
  });

  final SignupData signupData;

  @override
  State<SignupCnicScreen> createState() => _SignupCnicScreenState();
}

class _SignupCnicScreenState extends State<SignupCnicScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _cnicController;

  String? _frontPhotoPath;
  String? _backPhotoPath;
  bool _showFrontError = false;
  bool _showBackError = false;

  @override
  void initState() {
    super.initState();
    _cnicController =
        TextEditingController(text: widget.signupData.cnicNumber);
    _frontPhotoPath = widget.signupData.cnicFrontPath;
    _backPhotoPath = widget.signupData.cnicBackPath;
  }

  @override
  void dispose() {
    _cnicController.dispose();
    super.dispose();
  }

  void _saveToData() {
    widget.signupData.cnicNumber = _cnicController.text.trim();
    widget.signupData.cnicFrontPath = _frontPhotoPath;
    widget.signupData.cnicBackPath = _backPhotoPath;
  }

  String? _validateCnic(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return 'Please enter your CNIC number';
    }
    if (digits.length != 13) {
      return 'CNIC must be 13 digits (XXXXX-XXXXXXX-X)';
    }
    return null;
  }

  void _handleNext() {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _showFrontError = _frontPhotoPath == null;
      _showBackError = _backPhotoPath == null;
    });

    if (isFormValid && _frontPhotoPath != null && _backPhotoPath != null) {
      _saveToData();
      Navigator.pushNamed(
        context,
        '/signup/license',
        arguments: widget.signupData,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            _saveToData();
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const StepProgressBar(currentStep: 3),
                    const SizedBox(height: 24),
                    Text(
                      'CNIC Verification',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter your 13-digit CNIC number and upload clear photos of both sides.',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // CNIC Number
                    CustomTextField(
                      controller: _cnicController,
                      label: 'CNIC Number',
                      hint: 'XXXXX-XXXXXXX-X',
                      prefixIcon: Icons.badge_outlined,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      maxLength: 15,
                      inputFormatters: [
                        _CnicInputFormatter(),
                      ],
                      validator: _validateCnic,
                      onChanged: (_) => _saveToData(),
                    ),
                    const SizedBox(height: 20),

                    // CNIC Front Photo
                    ImageUploadCard(
                      title: 'CNIC Front Photo',
                      subtitle: 'Tap to take a photo or choose from gallery',
                      imagePath: _frontPhotoPath,
                      errorText: _showFrontError
                          ? 'Please upload the front photo of your CNIC'
                          : null,
                      onImageSelected: (path) {
                        setState(() {
                          _frontPhotoPath = path;
                          _showFrontError = false;
                        });
                        _saveToData();
                      },
                    ),
                    const SizedBox(height: 16),

                    // CNIC Back Photo
                    ImageUploadCard(
                      title: 'CNIC Back Photo',
                      subtitle: 'Tap to take a photo or choose from gallery',
                      imagePath: _backPhotoPath,
                      errorText: _showBackError
                          ? 'Please upload the back photo of your CNIC'
                          : null,
                      onImageSelected: (path) {
                        setState(() {
                          _backPhotoPath = path;
                          _showBackError = false;
                        });
                        _saveToData();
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

                    // Next button
                    PrimaryButton(
                      text: 'Next',
                      onPressed: _handleNext,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
