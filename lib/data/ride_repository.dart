import 'package:flutter/foundation.dart';
import '../models/ride.dart';
import '../models/ride_request.dart';
import '../models/user.dart';
import 'mock_data.dart';

/// Single in-memory source of truth for rides and ride requests.
class RideRepository extends ChangeNotifier {
  RideRepository()
      : _currentUser = MockData.currentUser,
        _rides = MockData.initialRides(),
        _requests = MockData.initialRequests();

  final User _currentUser;
  final List<Ride> _rides;
  final List<RideRequest> _requests;
  int _nextId = 100;

  // Optional hooks wired by MultiProvider to sync chat and notifications.
  void Function(Ride ride)? onRidePosted;
  void Function(Ride ride, RideRequest request)? onRequestCreated;
  void Function(Ride ride, RideRequest request)? onRequestAccepted;
  void Function(Ride ride, RideRequest request)? onRequestRejected;

  User get currentUser => _currentUser;

  List<Ride> get allRides => List.unmodifiable(_rides);

  /// Rides posted by the currently logged-in user (newest first).
  List<Ride> get myPostedRides {
    final list = _rides
        .where((ride) => ride.driver.id == _currentUser.id)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
  }

  /// Rides the current user posted OR has an accepted booking on.
  List<Ride> get myUpcomingRides {
    final acceptedRideIds = _requests
        .where((req) =>
            req.passenger.id == _currentUser.id &&
            req.status == RequestStatus.accepted)
        .map((req) => req.rideId)
        .toSet();

    final list = _rides
        .where((ride) =>
            ride.status == RideStatus.upcoming &&
            (ride.driver.id == _currentUser.id ||
                acceptedRideIds.contains(ride.id)))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
  }

  /// All ride requests sent by the current user (passenger view).
  List<RideRequest> get myRequests {
    final list = _requests
        .where((req) => req.passenger.id == _currentUser.id)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<RideRequest> myRequestsByStatus(RequestStatus status) {
    return myRequests.where((req) => req.status == status).toList();
  }

  Ride? getRideById(String rideId) {
    for (final ride in _rides) {
      if (ride.id == rideId) return ride;
    }
    return null;
  }

  /// All requests submitted for a specific ride (driver view).
  List<RideRequest> requestsForRide(String rideId) {
    final list = _requests.where((req) => req.rideId == rideId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int pendingRequestCount(String rideId) {
    return _requests
        .where((req) =>
            req.rideId == rideId && req.status == RequestStatus.pending)
        .length;
  }

  /// Returns the current user's active (non-cancelled) request for a ride.
  RideRequest? myRequestForRide(String rideId) {
    for (final req in _requests) {
      if (req.rideId == rideId &&
          req.passenger.id == _currentUser.id &&
          req.status != RequestStatus.cancelled) {
        return req;
      }
    }
    return null;
  }

  bool isUserDriver(Ride ride) => ride.driver.id == _currentUser.id;

  /// True only if the current user is the driver OR has an ACCEPTED booking.
  bool canUserAccessChat(String rideId) {
    final ride = getRideById(rideId);
    if (ride == null) return false;
    if (isUserDriver(ride)) return true;
    return _requests.any(
      (req) =>
          req.rideId == rideId &&
          req.passenger.id == _currentUser.id &&
          req.status == RequestStatus.accepted,
    );
  }

  /// Rides whose group chat the current user is allowed to see and open.
  List<Ride> get accessibleChatRides {
    return _rides.where((ride) => canUserAccessChat(ride.id)).toList();
  }

  /// Driver plus all accepted passengers for [rideId].
  List<User> participantsForRide(String rideId) {
    final ride = getRideById(rideId);
    if (ride == null) return const [];
    final participants = <User>[ride.driver];
    final seenIds = <String>{ride.driver.id};
    for (final req in _requests) {
      if (req.rideId == rideId &&
          req.status == RequestStatus.accepted &&
          seenIds.add(req.passenger.id)) {
        participants.add(req.passenger);
      }
    }
    return participants;
  }

  /// Looks up a user by ID across known rides, requests, and current user.
  User? getUserById(String userId) {
    if (_currentUser.id == userId) return _currentUser;
    for (final ride in _rides) {
      if (ride.driver.id == userId) return ride.driver;
    }
    for (final req in _requests) {
      if (req.passenger.id == userId) return req.passenger;
    }
    return null;
  }

  bool hasUserRequestedRide(String rideId) {
    return myRequestForRide(rideId) != null;
  }

  /// Search rides by optional origin, destination, and date.
  List<Ride> searchRides({
    String from = '',
    String to = '',
    DateTime? date,
  }) {
    final fromQuery = from.trim().toLowerCase();
    final toQuery = to.trim().toLowerCase();

    final list = _rides.where((ride) {
      if (ride.status != RideStatus.upcoming) return false;
      final matchesFrom =
          fromQuery.isEmpty || ride.from.toLowerCase().contains(fromQuery);
      final matchesTo =
          toQuery.isEmpty || ride.to.toLowerCase().contains(toQuery);
      final matchesDate = date == null ||
          (ride.dateTime.year == date.year &&
              ride.dateTime.month == date.month &&
              ride.dateTime.day == date.day);
      return matchesFrom && matchesTo && matchesDate;
    }).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return list;
  }

  /// Posts a new ride with the current user as the driver.
  Ride postRide({
    required String from,
    required String to,
    required DateTime dateTime,
    required int totalSeats,
    required int pricePerSeat,
    String notes = '',
  }) {
    final ride = Ride(
      id: 'ride_${_nextId++}',
      driver: _currentUser,
      from: from.trim(),
      to: to.trim(),
      dateTime: dateTime,
      totalSeats: totalSeats,
      seatsLeft: totalSeats,
      pricePerSeat: pricePerSeat,
      notes: notes.trim(),
      status: RideStatus.upcoming,
    );
    _rides.insert(0, ride);
    onRidePosted?.call(ride);
    notifyListeners();
    return ride;
  }

  /// Creates a pending request to join a ride. Returns an error message or null on success.
  String? requestToJoin(String rideId, {String pickupNote = ''}) {
    final ride = getRideById(rideId);
    if (ride == null) return 'Ride not found.';
    if (isUserDriver(ride)) return 'You cannot request your own ride.';
    if (hasUserRequestedRide(rideId)) {
      return 'You have already requested this ride.';
    }
    if (ride.isFull) return 'This ride is already full.';

    final request = RideRequest(
      id: 'req_${_nextId++}',
      rideId: rideId,
      passenger: _currentUser,
      pickupNote: pickupNote.trim(),
      status: RequestStatus.pending,
      createdAt: DateTime.now(),
    );
    _requests.insert(0, request);
    onRequestCreated?.call(ride, request);
    notifyListeners();
    return null;
  }

  /// Driver accepts a pending request and decreases seatsLeft by 1.
  String? acceptRequest(String requestId) {
    final request = _findRequest(requestId);
    if (request == null) return 'Request not found.';
    if (request.status != RequestStatus.pending) {
      return 'Request is no longer pending.';
    }

    final ride = getRideById(request.rideId);
    if (ride == null) return 'Ride not found.';
    if (ride.isFull) return 'No seats left on this ride.';

    request.status = RequestStatus.accepted;
    ride.seatsLeft -= 1;
    onRequestAccepted?.call(ride, request);
    notifyListeners();
    return null;
  }

  /// Driver rejects a pending request without changing seatsLeft.
  String? rejectRequest(String requestId) {
    final request = _findRequest(requestId);
    if (request == null) return 'Request not found.';
    if (request.status != RequestStatus.pending) {
      return 'Request is no longer pending.';
    }

    request.status = RequestStatus.rejected;
    final ride = getRideById(request.rideId);
    if (ride != null) {
      onRequestRejected?.call(ride, request);
    }
    notifyListeners();
    return null;
  }

  /// Passenger cancels their own pending request.
  String? cancelRequest(String requestId) {
    final request = _findRequest(requestId);
    if (request == null) return 'Request not found.';
    if (request.status != RequestStatus.pending) {
      return 'Only pending requests can be cancelled.';
    }

    request.status = RequestStatus.cancelled;
    notifyListeners();
    return null;
  }

  RideRequest? _findRequest(String requestId) {
    for (final req in _requests) {
      if (req.id == requestId) return req;
    }
    return null;
  }
}
