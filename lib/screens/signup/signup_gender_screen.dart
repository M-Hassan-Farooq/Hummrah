import 'package:flutter/material.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

class SignupGenderScreen extends StatefulWidget {
  const SignupGenderScreen({super.key, required this.signupData});

  final SignupData signupData;

  @override
  State<SignupGenderScreen> createState() => _SignupGenderScreenState();
}

class _SignupGenderScreenState extends State<SignupGenderScreen> {
  static const _options = ['Male', 'Female'];
  late String? _gender = _options.contains(widget.signupData.gender)
      ? widget.signupData.gender
      : null;

  void _continue() {
    if (_gender == null) return;
    widget.signupData.gender = _gender;
    Navigator.pushNamed(context, '/signup/phone', arguments: widget.signupData);
  }

  @override
  Widget build(BuildContext context) {
    final totalSteps = widget.signupData.role == 'passenger' ? 5 : 7;
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => Navigator.pop(context))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.horizontalPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppTheme.maxFormWidth),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                StepProgressBar(currentStep: 3, totalSteps: totalSteps),
                const SizedBox(height: AppTheme.space24),
                Text('What is your gender?', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: AppTheme.space8),
                Text(
                  _gender == null
                      ? 'Choose carefully. Gender cannot be changed after you select it.'
                      : 'Gender is locked after selection and cannot be changed.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppTheme.space16),
                for (final option in _options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.space8),
                    child: RadioListTile<String>(
                      value: option,
                      groupValue: _gender,
                      title: Text(option),
                      activeColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.borderRadius)),
                      tileColor: AppColors.softSurface.withValues(alpha: .45),
                      onChanged: _gender == null
                          ? (value) => setState(() => _gender = value)
                          : null,
                    ),
                  ),
                const SizedBox(height: AppTheme.space16),
                PrimaryButton(text: 'Continue', onPressed: _gender == null ? null : _continue),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
