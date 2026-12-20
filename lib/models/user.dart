/// Represents a user (driver or passenger) in the carpool app.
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

  /// Backwards-compatible alias for [ratingAverage].
  double get rating => ratingAverage;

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
    );
  }
}
