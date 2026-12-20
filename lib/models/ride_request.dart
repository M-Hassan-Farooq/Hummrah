import 'user.dart';

/// Status of a passenger's request to join a ride.
enum RequestStatus {
  pending,
  accepted,
  rejected,
  cancelled,
}

/// Represents a passenger requesting a seat on a driver's ride.
class RideRequest {
  RideRequest({
    required this.id,
    required this.rideId,
    required this.passenger,
    this.pickupNote = '',
    this.status = RequestStatus.pending,
    required this.createdAt,
    this.pickupPin,
    this.isPickedUp = false,
  });

  final String id;
  final String rideId;
  final User passenger;
  final String pickupNote;
  RequestStatus status;
  final DateTime createdAt;
  String? pickupPin;
  bool isPickedUp;
}
