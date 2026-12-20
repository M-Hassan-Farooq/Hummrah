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

  factory RideRequest.fromJson(
    Map<String, dynamic> json, {
    required User passenger,
  }) {
    final statusName = (json['status'] as String?) ?? 'pending';
    final parsedStatus = RequestStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => RequestStatus.pending,
    );
    return RideRequest(
      id: json['id'] as String,
      rideId: json['ride_id'] as String,
      passenger: passenger,
      pickupNote: (json['pickup_note'] as String?) ?? '',
      status: parsedStatus,
      createdAt: DateTime.parse(json['created_at'] as String),
      pickupPin: json['pickup_pin'] as String?,
      isPickedUp: (json['is_picked_up'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'ride_id': rideId,
        'passenger_id': passenger.id,
        'pickup_note': pickupNote,
        'status': status.name,
        'pickup_pin': pickupPin,
        'is_picked_up': isPickedUp,
      };
}
