/// Represents a user (driver or passenger) in the carpool app.
class User {
  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    this.completedRides = 0,
  });

  final String id;
  final String name;
  final String phone;
  final double rating;
  final int completedRides;
}
