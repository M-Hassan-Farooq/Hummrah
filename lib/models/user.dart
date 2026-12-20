/// Represents a user (driver or passenger) in the carpool app.
enum UserRole { passenger, driver, both }

enum DriverStatus { none, pending, verified, rejected }

class User {
  const User({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    required double rating,
    this.completedRides = 0,
    this.bio = '',
    this.gender = 'Prefer not to say',
    this.verified = false,
    double? ratingAverage,
    this.ratingCount = 0,
    this.blockedUserIds = const [],
    this.memberSince = 'Jan 2025',
    this.photoPath,
    this.role = UserRole.passenger,
    this.driverStatus = DriverStatus.none,
    this.licenseNumber,
    this.licenseExpiry,
    this.licenseFrontPath,
    this.licenseBackPath,
    this.ocrMatch = false,
    this.nameMatch = false,
    this.rejectionReason,
  }) : ratingAverage = ratingAverage ?? rating;

  final String id;
  final String name;
  final String phone;
  final String email;
  final int completedRides;
  final String bio;
  final String gender;
  final bool verified;
  final double ratingAverage;
  final int ratingCount;
  final List<String> blockedUserIds;
  final String memberSince;
  final String? photoPath;
  final UserRole role;
  final DriverStatus driverStatus;
  final String? licenseNumber;
  final String? licenseExpiry;
  final String? licenseFrontPath;
  final String? licenseBackPath;
  final bool ocrMatch;
  final bool nameMatch;
  final String? rejectionReason;

  /// Backwards-compatible alias for [ratingAverage].
  double get rating => ratingAverage;

  factory User.fromJson(Map<String, dynamic> json) {
    final avg = (json['rating_average'] as num?)?.toDouble() ?? 0.0;
    return User(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      rating: avg,
      ratingAverage: avg,
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      completedRides: (json['completed_rides'] as num?)?.toInt() ?? 0,
      bio: (json['bio'] as String?) ?? '',
      gender: (json['gender'] as String?) ?? 'Prefer not to say',
      verified: (json['verified'] as bool?) ?? false,
      photoPath: json['photo_url'] as String?,
      role: UserRole.values.firstWhere(
        (value) => value.name == json['role'],
        orElse: () => UserRole.passenger,
      ),
      driverStatus: DriverStatus.values.firstWhere(
        (value) => value.name == json['driver_status'],
        orElse: () => DriverStatus.none,
      ),
      licenseNumber: json['license_number'] as String?,
      licenseExpiry: json['license_expiry'] as String?,
      licenseFrontPath: json['license_front_path'] as String?,
      licenseBackPath: json['license_back_path'] as String?,
      ocrMatch: (json['ocr_match'] as bool?) ?? false,
      nameMatch: (json['name_match'] as bool?) ?? false,
      rejectionReason: json['rejection_reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'bio': bio,
        'gender': gender,
        'verified': verified,
        'rating_average': ratingAverage,
        'rating_count': ratingCount,
        'completed_rides': completedRides,
        'photo_url': photoPath,
        'role': role.name,
        'driver_status': driverStatus.name,
        'rejection_reason': rejectionReason,
      };

  User copyWith({
    String? name,
    String? phone,
    String? email,
    int? completedRides,
    String? bio,
    String? gender,
    bool? verified,
    double? ratingAverage,
    int? ratingCount,
    List<String>? blockedUserIds,
    String? memberSince,
    String? photoPath,
    UserRole? role,
    DriverStatus? driverStatus,
    String? licenseNumber,
    String? licenseExpiry,
    String? licenseFrontPath,
    String? licenseBackPath,
    bool? ocrMatch,
    bool? nameMatch,
    String? rejectionReason,
    bool clearRejectionReason = false,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      rating: ratingAverage ?? this.ratingAverage,
      ratingAverage: ratingAverage ?? this.ratingAverage,
      completedRides: completedRides ?? this.completedRides,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      verified: verified ?? this.verified,
      ratingCount: ratingCount ?? this.ratingCount,
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
      memberSince: memberSince ?? this.memberSince,
      photoPath: photoPath ?? this.photoPath,
      role: role ?? this.role,
      driverStatus: driverStatus ?? this.driverStatus,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      licenseFrontPath: licenseFrontPath ?? this.licenseFrontPath,
      licenseBackPath: licenseBackPath ?? this.licenseBackPath,
      ocrMatch: ocrMatch ?? this.ocrMatch,
      nameMatch: nameMatch ?? this.nameMatch,
      rejectionReason: clearRejectionReason
          ? null
          : rejectionReason ?? this.rejectionReason,
    );
  }
}
