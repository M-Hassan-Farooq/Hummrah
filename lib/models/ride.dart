import 'user.dart';

/// Lifecycle status of a posted ride.
enum RideStatus {
  upcoming,
  completed,
}

/// Represents a carpool ride posted by a driver.
class Ride {
  Ride({
    required this.id,
    required this.driver,
    required this.from,
    required this.to,
    required this.dateTime,
    required this.totalSeats,
    required this.seatsLeft,
    required this.pricePerSeat,
    this.notes = '',
    this.status = RideStatus.upcoming,
  });

  final String id;
  final User driver;
  final String from;
  final String to;
  final DateTime dateTime;
  final int totalSeats;
  int seatsLeft;
  final int pricePerSeat; // PKR
  final String notes;
  RideStatus status;

  bool get isFull => seatsLeft <= 0;
}
