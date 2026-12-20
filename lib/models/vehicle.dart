/// Represents a driver's car details.
class Vehicle {
  const Vehicle({
    required this.makeModel,
    required this.color,
    required this.plateNumber,
    required this.seats,
    this.photoPath,
  });

  final String makeModel;
  final String color;
  final String plateNumber;
  final int seats;
  final String? photoPath;

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      makeModel: (json['make_model'] as String?) ?? '',
      color: (json['color'] as String?) ?? '',
      plateNumber: (json['plate_number'] as String?) ?? '',
      seats: (json['seats'] as num?)?.toInt() ?? 4,
      photoPath: (json['photo_path'] ?? json['photo_url']) as String?,
    );
  }

  Map<String, dynamic> toJson(String userId) => {
        'user_id': userId,
        'make_model': makeModel,
        'color': color,
        'plate_number': plateNumber,
        'seats': seats,
        'photo_path': photoPath,
      };

  Vehicle copyWith({
    String? makeModel,
    String? color,
    String? plateNumber,
    int? seats,
    String? photoPath,
  }) {
    return Vehicle(
      makeModel: makeModel ?? this.makeModel,
      color: color ?? this.color,
      plateNumber: plateNumber ?? this.plateNumber,
      seats: seats ?? this.seats,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
