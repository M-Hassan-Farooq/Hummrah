import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/image_upload_card.dart';
import '../../data/supabase_service.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../widgets/app_snackbar.dart';

/// Step 1 of 4: Basic account information.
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
  bool _showLicenseError = false;
  bool _isCreating = false;
  bool _isResendingConfirmation = false;
  String? _licensePhotoPath;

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
    _licensePhotoPath = widget.signupData.licenseFrontPath;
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

  bool get _hasUnsavedInput =>
      _nameController.text.isNotEmpty ||
      _emailController.text.isNotEmpty ||
      _passwordController.text.isNotEmpty ||
      _confirmPasswordController.text.isNotEmpty;

  Future<void> _handleBack() async {
    if (_hasUnsavedInput) {
      final discard = await ConfirmDialog.confirmDiscard(context);
      if (!discard || !mounted) return;
    }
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

  Future<void> _showEmailConfirmationPrompt(String email) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm your email'),
        content: Text('We sent a confirmation link to $email. Open it before logging in.'),
        actions: [
          TextButton(
            onPressed: _isResendingConfirmation
                ? null
                : () async {
              if (_isResendingConfirmation) return;
              setState(() => _isResendingConfirmation = true);
              try {
                await SupabaseService.client.auth.resend(
                  type: OtpType.signup,
                  email: email,
                );
                if (mounted) {
                  AppSnackbar.showSuccess(
                    context,
                    'Confirmation email sent. Check your inbox and spam folder.',
                  );
                }
              } on AuthException catch (e) {
                if (mounted) AppSnackbar.showError(context, e.message);
              } catch (_) {
                if (mounted) {
                  AppSnackbar.showError(context, AppStrings.errorGeneric);
                }
              } finally {
                if (mounted) setState(() => _isResendingConfirmation = false);
              }
            },
            child: Text(_isResendingConfirmation ? 'Sending…' : 'Resend email'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
            child: const Text('Go to login'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleNext() async {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _showTermsError = !_acceptedTerms;
      _showLicenseError = widget.signupData.role == 'driver' &&
          (_licensePhotoPath == null || _licensePhotoPath!.isEmpty);
    });

    if (isFormValid && _acceptedTerms &&
        (widget.signupData.role != 'driver' ||
            (_licensePhotoPath != null && _licensePhotoPath!.isNotEmpty))) {
      _saveToData();
      if (!SupabaseService.isConfigured) {
        AppSnackbar.showError(context, 'Account service is not configured.');
        return;
      }
      setState(() => _isCreating = true);
      try {
        final response = await SupabaseService.signUpWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          data: {'name': _nameController.text.trim(), 'role': widget.signupData.role},
        );
        final user = response.user;
        if (user == null) throw AuthException('Account could not be created.');
        if (response.session == null) {
          if (!mounted) return;
          await _showEmailConfirmationPrompt(_emailController.text.trim());
          return;
        }
        String? licenseUrl;
        if (widget.signupData.role == 'driver') {
          licenseUrl = await SupabaseService.uploadPrivateFile(
            bucket: 'licenses',
            storagePath: '${user.id}/license.${_licensePhotoPath!.split('.').last}',
            localPath: _licensePhotoPath!,
          );
        }
        await SupabaseService.client.auth.updateUser(
          UserAttributes(
            data: {
              'role': widget.signupData.role,
              if (licenseUrl != null) 'license_path': licenseUrl,
            },
          ),
        );
        await SupabaseService.client.from('profiles').upsert({
          'id': user.id,
          'name': _nameController.text.trim(),
          'phone': '',
          'email': _emailController.text.trim(),
          'cnic_number': '',
          'verified': false,
        });
        await context.read<ProfileRepository>().loadFromSupabase();
        if (!mounted) return;
        final profileRepo = context.read<ProfileRepository>();
        await context.read<RideRepository>().loadFromSupabase(
              currentUser: profileRepo.currentUser,
              knownUsers: profileRepo.allUsers,
            );
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
      } on AuthException catch (e) {
        if (mounted) AppSnackbar.showError(context, e.message);
      } catch (e) {
        if (mounted) AppSnackbar.showError(context, e.toString());
      } finally {
        if (mounted) setState(() => _isCreating = false);
      }
    }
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

                    Text('I want to sign up as', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'passenger', label: Text('Passenger'), icon: Icon(Icons.person_outline)),
                        ButtonSegment(value: 'driver', label: Text('Driver'), icon: Icon(Icons.drive_eta_outlined)),
                      ],
                      selected: {widget.signupData.role},
                      onSelectionChanged: (value) => setState(() => widget.signupData.role = value.first),
                    ),
                    if (widget.signupData.role == 'driver') ...[
                      const SizedBox(height: AppTheme.space16),
                      ImageUploadCard(
                        title: "Driver's License Photo",
                        subtitle: 'Upload a clear photo of your license',
                        imagePath: _licensePhotoPath,
                        onImageSelected: (path) => setState(() {
                          _licensePhotoPath = path;
                          widget.signupData.licenseFrontPath = path;
                          _showLicenseError = false;
                        }),
                      ),
                      if (_showLicenseError)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            "Please upload your driver's license photo",
                            style: TextStyle(color: AppColors.error, fontSize: 12),
                          ),
                        ),
                    ],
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
                      text: 'Create Account',
                      isLoading: _isCreating,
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
