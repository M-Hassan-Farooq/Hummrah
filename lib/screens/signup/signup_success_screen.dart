import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../data/supabase_service.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

class SignupSuccessScreen extends StatefulWidget {
  const SignupSuccessScreen({super.key, required this.signupData});

  final SignupData signupData;

  @override
  State<SignupSuccessScreen> createState() => _SignupSuccessScreenState();
}

class _SignupSuccessScreenState extends State<SignupSuccessScreen> {
  bool _isCreating = true;
  bool _isResending = false;
  bool _accountReady = false;
  bool _needsEmailConfirmation = false;
  bool _existingAccount = false;
  String? _error;

  bool get _isDriver => widget.signupData.role != 'passenger';

  String get _phoneForStorage {
    final digits = widget.signupData.phone.replaceAll(RegExp(r'\D'), '');
    return digits.startsWith('92') ? '+$digits' : '+92$digits';
  }

  String _extension(String path) {
    final dot = path.lastIndexOf('.');
    final slash = path.lastIndexOf(Platform.pathSeparator);
    return dot > slash ? path.substring(dot + 1).toLowerCase() : 'jpg';
  }

  @override
  void initState() {
    super.initState();
    _createAccount();
  }

  Future<void> _createAccount() async {
    if (!SupabaseService.isConfigured) {
      setState(() {
        _isCreating = false;
        _error = 'Account service is not configured.';
      });
      return;
    }

    try {
      final driverStatus = _isDriver ? 'pending' : 'none';
      final vehicle = widget.signupData.vehicle;
      final license = widget.signupData.driverLicense;
      final expiry = license == null
          ? null
          : '${license.expiryDate.year.toString().padLeft(4, '0')}-'
              '${license.expiryDate.month.toString().padLeft(2, '0')}-'
              '${license.expiryDate.day.toString().padLeft(2, '0')}';
      final signedInUser = SupabaseService.currentAuthUser;
      final isResumingSignup = signedInUser?.email?.trim().toLowerCase() ==
          widget.signupData.email.trim().toLowerCase();
      final response = isResumingSignup
          ? null
          : await SupabaseService.signUpWithEmail(
              email: widget.signupData.email.trim(),
              password: widget.signupData.password,
              data: {
                'name': widget.signupData.fullName.trim(),
                'role': widget.signupData.role,
                'driver_status': driverStatus,
                'phone': _phoneForStorage,
                'gender': widget.signupData.gender ?? 'Prefer not to say',
                if (vehicle != null)
                  'vehicle': {
                    'make_model': vehicle.makeModel,
                    'color': vehicle.color,
                    'plate_number': vehicle.plateNumber,
                    'seats': vehicle.seats,
                    'photo_path': vehicle.photoPath,
                  },
                if (license != null) ...{
                  'license_number': license.number,
                  'license_expiry': expiry,
            'license_front_path': license.frontPhotoPath,
            'license_back_path': license.backPhotoPath,
                  'ocr_match': license.ocrMatch,
                  'name_match': license.nameMatch,
                },
              },
            );
      final user = isResumingSignup ? signedInUser : response?.user;
      if (user == null) throw AuthException('Account could not be created.');
      if (!isResumingSignup && response?.session == null) {
        if (!mounted) return;
        setState(() {
          _isCreating = false;
          _needsEmailConfirmation = true;
        });
        return;
      }

      String? frontStoragePath;
      String? backStoragePath;
      if (license != null) {
        frontStoragePath = await SupabaseService.uploadPrivateFile(
          bucket: 'licenses',
          storagePath:
              '${user.id}/license_front.${_extension(license.frontPhotoPath)}',
          localPath: license.frontPhotoPath,
        );
        final backPath = license.backPhotoPath;
        if (backPath != null) {
          backStoragePath = await SupabaseService.uploadPrivateFile(
            bucket: 'licenses',
            storagePath: '${user.id}/license_back.${_extension(backPath)}',
            localPath: backPath,
          );
        }
      }

      await SupabaseService.client.auth.updateUser(
        UserAttributes(
          data: {
            'role': widget.signupData.role,
            'driver_status': driverStatus,
            'phone': _phoneForStorage,
            'gender': widget.signupData.gender ?? 'Prefer not to say',
            if (vehicle != null)
              'vehicle': {
                'make_model': vehicle.makeModel,
                'color': vehicle.color,
                'plate_number': vehicle.plateNumber,
                'seats': vehicle.seats,
                'photo_path': vehicle.photoPath,
              },
            if (license != null) ...{
              'license_number': license.number,
              'license_expiry': expiry,
              'license_front_path': frontStoragePath,
              'license_back_path': backStoragePath,
              'ocr_match': license.ocrMatch,
              'name_match': license.nameMatch,
            },
          },
        ),
      );
      final profileRepo = context.read<ProfileRepository>();
      await profileRepo.loadFromSupabase();
      if (vehicle != null) await profileRepo.saveVehicle(vehicle);
      if (license != null && frontStoragePath != null) {
        await profileRepo.saveDriverLicense(
          license,
          frontStoragePath: frontStoragePath,
          backStoragePath: backStoragePath,
        );
      }
      if (!mounted) return;
      await context.read<RideRepository>().loadFromSupabase(
            currentUser: profileRepo.currentUser,
            knownUsers: profileRepo.allUsers,
          );
      if (!mounted) return;
      setState(() {
        _isCreating = false;
        _accountReady = true;
      });
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _isCreating = false;
          _error = e.message;
          _existingAccount = e.message.toLowerCase().contains('already registered');
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCreating = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _resendConfirmation() async {
    if (_isResending) return;
    setState(() => _isResending = true);
    try {
      await SupabaseService.resendSignupConfirmation(
        widget.signupData.email.trim(),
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
      if (mounted) AppSnackbar.showError(context, 'Could not send confirmation email.');
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _goHome() {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final totalSteps = _isDriver ? 7 : 5;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.horizontalPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppTheme.maxFormWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StepProgressBar(currentStep: totalSteps, totalSteps: totalSteps),
                  const SizedBox(height: AppTheme.space24),
                  Icon(
                    _needsEmailConfirmation
                        ? Icons.mark_email_unread_outlined
                        : _accountReady
                            ? Icons.check_circle_outline_rounded
                            : Icons.person_add_alt_1_rounded,
                    size: 64,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: AppTheme.space16),
                  Text(
                    _needsEmailConfirmation
                        ? 'Verify your email address'
                        : _accountReady
                            ? 'Account created'
                            : 'Creating your account',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppTheme.space8),
                  Text(
                    _needsEmailConfirmation
                        ? 'We sent a confirmation link to ${widget.signupData.email}. Confirm your email before logging in.'
                        : _accountReady && _isDriver
                            ? 'Verification pending. Your driver account is waiting for review.'
                            : _accountReady
                                ? 'Your passenger account is ready.'
                                : _error ?? 'Please wait while we finish signup.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (_needsEmailConfirmation) ...[
                    const SizedBox(height: AppTheme.space16),
                    OutlinedButton(
                      onPressed: _isResending ? null : _resendConfirmation,
                      child: Text(
                        _isResending ? 'Sending…' : 'Resend confirmation email',
                      ),
                    ),
                    const SizedBox(height: AppTheme.space8),
                    PrimaryButton(
                      text: 'Go to login',
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (_) => false,
                      ),
                    ),
                  ] else if (_accountReady) ...[
                    const SizedBox(height: AppTheme.space24),
                    PrimaryButton(text: 'Go to Home', onPressed: _goHome),
                  ] else if (_error != null) ...[
                    const SizedBox(height: AppTheme.space24),
                    PrimaryButton(
                      text: _existingAccount ? 'Go to login' : 'Try again',
                      onPressed: _existingAccount
                          ? () => Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/login',
                                (_) => false,
                              )
                          : _createAccount,
                    ),
                  ] else ...[
                    const SizedBox(height: AppTheme.space24),
                    const Center(child: CircularProgressIndicator()),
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
