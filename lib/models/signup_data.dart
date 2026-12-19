/// Simple shared state object passed across all 4 signup steps
/// so entered values and selected document photos are preserved
/// when navigating forward or back.
class SignupData {
  // Step 1: Account Info
  String fullName = '';
  String email = '';
  String password = '';
  String confirmPassword = '';
  bool acceptedTerms = false;

  // Step 2: Phone & OTP
  String phone = ''; // 10 digits without +92 prefix, e.g. 3001234567
  bool otpSent = false;
  String otpCode = '';

  // Step 3: CNIC
  String cnicNumber = ''; // Formatted XXXXX-XXXXXXX-X
  String? cnicFrontPath;
  String? cnicBackPath;

  // Step 4: Driver's License
  String? licenseFrontPath;
  String? licenseBackPath;
  bool skippedLicense = false;
}
