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
