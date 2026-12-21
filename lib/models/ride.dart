import 'user.dart';

/// Lifecycle status of a posted ride.
enum RideStatus {
  upcoming,
  active,
  completed,
  cancelled,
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
    this.womenOnly = false,
    this.routePolyline = '',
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
  final bool womenOnly;
  final String routePolyline;

  bool get isFull => seatsLeft <= 0;

  factory Ride.fromJson(Map<String, dynamic> json, {required User driver}) {
    final statusName = (json['status'] as String?) ?? 'upcoming';
    final parsedStatus = RideStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => RideStatus.upcoming,
    );
    return Ride(
      id: json['id'] as String,
      driver: driver,
      from: (json['from_location'] as String?) ?? '',
      to: (json['to_location'] as String?) ?? '',
      dateTime: DateTime.parse(json['departure_time'] as String),
      totalSeats: (json['total_seats'] as num?)?.toInt() ?? 1,
      seatsLeft: (json['seats_left'] as num?)?.toInt() ?? 0,
      pricePerSeat: (json['price_per_seat'] as num?)?.toInt() ?? 0,
      notes: (json['notes'] as String?) ?? '',
      status: parsedStatus,
      womenOnly: (json['women_only'] as bool?) ?? false,
      routePolyline: (json['route_polyline'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'driver_id': driver.id,
        'from_location': from,
        'to_location': to,
        'departure_time': dateTime.toIso8601String(),
        'total_seats': totalSeats,
        'seats_left': seatsLeft,
        'price_per_seat': pricePerSeat,
        'notes': notes,
        'status': status.name,
        'women_only': womenOnly,
        if (routePolyline.isNotEmpty) 'route_polyline': routePolyline,
      };
}
