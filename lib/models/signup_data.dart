import 'vehicle.dart';
import 'driver_license_submission.dart';

/// Simple shared state object passed across all signup steps
/// so entered values and selected document photos are preserved
/// when navigating forward or back.
class SignupData {
  // Step 1: Account Info
  String fullName = '';
  String email = '';
  String password = '';
  String confirmPassword = '';
  bool acceptedTerms = false;
  String role = 'passenger';
  String? gender;

  // Optional phone number
  String phone = ''; // 10 digits without +92 prefix, e.g. 3001234567
  bool otpSent = false;
  String otpCode = '';

  Vehicle? vehicle;
  DriverLicenseSubmission? driverLicense;
}
