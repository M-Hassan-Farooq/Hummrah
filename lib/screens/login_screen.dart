import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/connectivity_service.dart';
import '../data/profile_repository.dart';
import '../data/ride_repository.dart';
import '../data/supabase_service.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/brand_decor.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/dismiss_keyboard.dart';
import '../widgets/primary_button.dart';

/// Login screen with email/phone and password validation (front-end only).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _identifierFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _isSubmitting = false;

  // Matches standard email format
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  // Matches Pakistani mobile numbers: 03XXXXXXXXX, +923XXXXXXXXX, or 923XXXXXXXXX
  static final _pkPhoneRegex = RegExp(r'^(?:\+92|92|0)3\d{9}$');

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateEmailOrPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email or phone number';
    }

    final normalizedPhone = trimmed.replaceAll(RegExp(r'[\s-]'), '');
    final isValidEmail = _emailRegex.hasMatch(trimmed);
    final isValidPhone = _pkPhoneRegex.hasMatch(normalizedPhone);

    if (!isValidEmail && !isValidPhone) {
      return 'Enter a valid email or phone (e.g. 0300 1234567)';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (context.read<ConnectivityService>().isOffline) {
      AppSnackbar.showError(context, AppStrings.offlineActionBlocked);
      return;
    }

    setState(() => _isSubmitting = true);

    if (SupabaseService.isConfigured) {
      final identifier = _identifierController.text.trim();
      if (!identifier.contains('@')) {
        setState(() => _isSubmitting = false);
        AppSnackbar.showError(
          context,
          'Please log in with your email address.',
        );
        return;
      }
      try {
        await SupabaseService.signInWithEmail(
          email: identifier,
          password: _passwordController.text,
        );
        if (!mounted) return;
        await context.read<ProfileRepository>().loadFromSupabase();
        if (!mounted) return;
        final profileRepo = context.read<ProfileRepository>();
        await context.read<RideRepository>().loadFromSupabase(
              currentUser: profileRepo.currentUser,
              knownUsers: profileRepo.allUsers,
            );
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        Navigator.pushReplacementNamed(context, '/home');
      } on AuthException catch (e) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        AppSnackbar.showError(context, e.message);
      } catch (_) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        AppSnackbar.showError(context, AppStrings.errorGeneric);
      }
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _handleForgotPassword() {
    AppSnackbar.showInfo(context, AppStrings.forgotPasswordSoon);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: DismissKeyboard(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Green brand header with skyline and truck-art edge
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.secondary, AppColors.primary],
                  ),
                ),
                child: Column(
                  children: [
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Semantics(
                          label: '${AppStrings.appName} logo',
                          child: const Column(
                            children: [
                              HummrahLogoMark(size: 60),
                              SizedBox(height: 10),
                              HummrahWordmark(fontSize: 28),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SkylineSilhouette(
                      height: 70,
                      color: AppColors.onPrimary.withValues(alpha: 0.1),
                      towerColor: AppColors.onPrimary.withValues(alpha: 0.12),
                    ),
                    const TruckArtBorder(height: 12),
                  ],
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.horizontalPadding,
                    vertical: AppTheme.space24,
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
                          AppStrings.welcomeBack,
                          style: textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'خوش آمدید',
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.maroon,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppTheme.space12),
                        Text(
                          AppStrings.loginSubtitle,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            color: AppColors.textHint,
                          ),
                        ),
                        const SizedBox(height: AppTheme.space24),

                        // Email or Phone
                        CustomTextField(
                          controller: _identifierController,
                          focusNode: _identifierFocus,
                          nextFocusNode: _passwordFocus,
                          label: AppStrings.emailOrPhoneLabel,
                          hint: AppStrings.emailOrPhoneHint,
                          prefixIcon: Icons.person_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                          ],
                          validator: _validateEmailOrPhone,
                        ),
                        const SizedBox(height: AppTheme.space16),

                        // Password
                        CustomTextField(
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          label: AppStrings.passwordLabel,
                          hint: AppStrings.passwordHint,
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          validator: _validatePassword,
                          onFieldSubmitted: (_) => _handleLogin(),
                        ),
                        const SizedBox(height: AppTheme.space8),

                        // Forgot password link (placeholder)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: _handleForgotPassword,
                            child: const Text(AppStrings.forgotPassword),
                          ),
                        ),
                        const SizedBox(height: AppTheme.space16),

                        // Login button
                        PrimaryButton(
                          text: AppStrings.loginButton,
                          isLoading: _isSubmitting,
                          onPressed: _handleLogin,
                        ),
                        const SizedBox(height: AppTheme.space24),

                        // Link to Signup
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              AppStrings.noAccount,
                              style: textTheme.bodyMedium,
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/signup');
                              },
                              child: const Text(
                                AppStrings.signUp,
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
