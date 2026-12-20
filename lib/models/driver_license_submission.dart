class DriverLicenseSubmission {
  const DriverLicenseSubmission({
    required this.number,
    required this.expiryDate,
    required this.frontPhotoPath,
    this.backPhotoPath,
    required this.ocrMatch,
    required this.nameMatch,
  });

  final String number;
  final DateTime expiryDate;
  final String frontPhotoPath;
  final String? backPhotoPath;
  final bool ocrMatch;
  final bool nameMatch;
}
