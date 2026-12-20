import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/otp_input.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

/// Pakistani phone number and dummy 6-digit OTP verification.
class SignupPhoneOtpScreen extends StatefulWidget {
  const SignupPhoneOtpScreen({
    super.key,
    required this.signupData,
  });

  final SignupData signupData;

  @override
  State<SignupPhoneOtpScreen> createState() => _SignupPhoneOtpScreenState();
}

class _SignupPhoneOtpScreenState extends State<SignupPhoneOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController;

  late bool _otpSent;
  late String _otpCode;
  int _secondsRemaining = 0;
  Timer? _countdownTimer;
  bool _isSending = false;
  bool _isVerifying = false;

  // Pakistani mobile number after +92 prefix: 3XX XXXXXXX (10 digits starting with 3)
  static final _phoneRegex = RegExp(r'^3\d{9}$');

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.signupData.phone);
    _otpSent = widget.signupData.otpSent;
    _otpCode = widget.signupData.otpCode;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _phoneController.dispose();
    super.dispose();
  }

  void _saveToData() {
    widget.signupData.phone = _phoneController.text.trim();
    widget.signupData.otpSent = _otpSent;
    widget.signupData.otpCode = _otpCode;
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return 'Please enter your phone number';
    }
    if (!_phoneRegex.hasMatch(digits)) {
      return 'Enter 10 digits starting with 3 (e.g. 3001234567)';
    }
    return null;
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    setState(() {
      _secondsRemaining = 30;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
        });
      } else {
        setState(() {
          _secondsRemaining -= 1;
        });
      }
    });
  }

  Future<void> _handleSendOtp() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSending = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    setState(() {
      _isSending = false;
      _otpSent = true;
    });
    _saveToData();
    _startCountdown();

    // Dummy OTP logic: no SMS is actually sent.
    AppSnackbar.showInfo(
      context,
      'Demo OTP sent to +92 ${_phoneController.text.trim()}. Enter any 6 digits.',
    );
  }

  Future<void> _handleVerify() async {
    FocusScope.of(context).unfocus();
    // Dummy logic: any 6-digit code is accepted (no real backend verification).
    if (_otpCode.length != 6) return;

    setState(() => _isVerifying = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    setState(() => _isVerifying = false);

    _saveToData();
    Navigator.pushNamed(
      context,
      widget.signupData.role != 'passenger'
          ? '/signup/vehicle'
          : '/signup/success',
      arguments: widget.signupData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canVerify = _otpSent && _otpCode.length == 6;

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
                      currentStep: 4,
                      totalSteps: widget.signupData.role == 'passenger' ? 5 : 7,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Verify Phone Number',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter your Pakistani mobile number to receive a 6-digit verification code.',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Phone number with +92 prefix
                    CustomTextField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      hint: '3001234567',
                      prefixIcon: Icons.phone_outlined,
                      prefixText: '+92 ',
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      maxLength: 10,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: _validatePhone,
                      onChanged: (_) => _saveToData(),
                      onFieldSubmitted: (_) => _handleSendOtp(),
                    ),
                    const SizedBox(height: AppTheme.space16),

                    if (!_otpSent)
                      PrimaryButton(
                        text: 'Send OTP',
                        isLoading: _isSending,
                        onPressed: _handleSendOtp,
                      ),

                    if (_otpSent) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Enter 6-digit code',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OtpInput(
                        initialCode: _otpCode,
                        onChanged: (code) {
                          setState(() {
                            _otpCode = code;
                          });
                          _saveToData();
                        },
                      ),
                      const SizedBox(height: 12),

                      // Resend countdown timer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _secondsRemaining > 0
                                ? 'Resend OTP in ${_secondsRemaining}s'
                                : "Didn't receive the code?",
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textHint,
                            ),
                          ),
                          if (_secondsRemaining == 0)
                            TextButton(
                              onPressed: _handleSendOtp,
                              child: const Text('Resend OTP'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Verify button enabled only when all 6 digits are entered
                      PrimaryButton(
                        text: 'Verify',
                        isLoading: _isVerifying,
                        onPressed: canVerify ? _handleVerify : null,
                      ),
                    ],
                    const SizedBox(height: AppTheme.space16),
                  ],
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
