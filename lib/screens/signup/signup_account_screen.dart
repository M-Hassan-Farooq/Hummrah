import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

/// First signup step: collect account information.
class SignupAccountScreen extends StatefulWidget {
  const SignupAccountScreen({
    super.key,
    required this.signupData,
  });

  final SignupData signupData;

  @override
  State<SignupAccountScreen> createState() => _SignupAccountScreenState();
}

class _SignupAccountScreenState extends State<SignupAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  late bool _acceptedTerms;
  bool _showTermsError = false;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.signupData.fullName);
    _emailController = TextEditingController(text: widget.signupData.email);
    _passwordController =
        TextEditingController(text: widget.signupData.password);
    _confirmPasswordController =
        TextEditingController(text: widget.signupData.confirmPassword);
    _acceptedTerms = widget.signupData.acceptedTerms;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _handleBack() async {
    _saveToData();
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _saveToData() {
    widget.signupData.fullName = _nameController.text.trim();
    widget.signupData.email = _emailController.text.trim();
    widget.signupData.password = _passwordController.text;
    widget.signupData.confirmPassword = _confirmPasswordController.text;
    widget.signupData.acceptedTerms = _acceptedTerms;
  }

  String? _validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please create a password';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final confirmPassword = value ?? '';
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (confirmPassword != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _handleNext() async {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_acceptedTerms);
    if (!isFormValid || !_acceptedTerms) return;

    _saveToData();
    await Navigator.pushNamed(
      context,
      '/signup/role',
      arguments: widget.signupData,
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
        ),
        body: DismissKeyboard(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.horizontalPadding,
                  vertical: AppTheme.space12,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxFormWidth,
                  ),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                    StepProgressBar(
                      currentStep: 1,
                      totalSteps: widget.signupData.role == 'passenger' ? 5 : 7,
                    ),
                    const SizedBox(height: AppTheme.space24),
                    Text(
                      AppStrings.createAccount,
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppTheme.space8),
                    Text(
                      'Join ${AppTheme.appName} and start sharing rides.',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        color: AppTheme.textMutedAccessible,
                      ),
                    ),
                    const SizedBox(height: AppTheme.space24),

                    // Full Name
                    CustomTextField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      nextFocusNode: _emailFocus,
                      label: 'Full Name',
                      hint: 'e.g. Ali Ahmed',
                      prefixIcon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      validator: _validateName,
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Email
                    CustomTextField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      nextFocusNode: _passwordFocus,
                      label: 'Email Address',
                      hint: 'name@email.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Password
                    CustomTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      nextFocusNode: _confirmFocus,
                      label: 'Password',
                      hint: 'At least 8 characters',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Confirm Password
                    CustomTextField(
                      controller: _confirmPasswordController,
                      focusNode: _confirmFocus,
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: _validateConfirmPassword,
                      onFieldSubmitted: (_) => _handleNext(),
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Terms & Privacy Policy checkbox (>= 48dp touch target)
                    Semantics(
                      toggled: _acceptedTerms,
                      label: 'I agree to the Terms and Privacy Policy',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setState(() {
                            _acceptedTerms = !_acceptedTerms;
                            if (_acceptedTerms) {
                              _showTermsError = false;
                            }
                          });
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Checkbox(
                                value: _acceptedTerms,
                                onChanged: (value) {
                                  setState(() {
                                    _acceptedTerms = value ?? false;
                                    if (_acceptedTerms) {
                                      _showTermsError = false;
                                    }
                                  });
                                },
                              ),
                              const SizedBox(width: AppTheme.space8),
                              Expanded(
                                child: Text(
                                  'I agree to the Terms & Privacy Policy',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_showTermsError)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(start: 12, top: 4),
                        child: Text(
                          'You must agree to the Terms & Privacy Policy',
                          style: TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppTheme.space24),

                    // Next button
                    PrimaryButton(
                      text: 'Continue',
                      onPressed: _handleNext,
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Link back to Login
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: _handleBack,
                          child: const Text('Login'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.space12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    ),
    ),
    );
  }
}
