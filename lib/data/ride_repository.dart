import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/ride.dart';
import '../models/ride_request.dart';
import '../models/user.dart';
import 'supabase_service.dart';

/// Single in-memory source of truth for rides and ride requests.
class RideRepository extends ChangeNotifier {
  RideRepository()
      : _currentUser = const User(id: '', name: 'Guest', phone: '', rating: 0),
        _rides = [],
        _requests = [];

  User _currentUser;
  List<Ride> _rides;
  List<RideRequest> _requests;
  int _nextId = 100;
  final Random _random = Random();

  // Optional hooks wired by MultiProvider to sync chat, notifications, and blocks.
  void Function(Ride ride)? onRidePosted;
  void Function(Ride ride, RideRequest request)? onRequestCreated;
  void Function(Ride ride, RideRequest request)? onRequestAccepted;
  void Function(Ride ride, RideRequest request)? onRequestRejected;
  void Function(Ride ride)? onRideEnded;
  bool Function(String userId)? isUserBlocked;

  User get currentUser => _currentUser;

  /// Restores rides from Supabase for the signed-in user and other users.
  Future<void> loadFromSupabase({
    required User currentUser,
    Iterable<User> knownUsers = const [],
  }) async {
    if (!SupabaseService.isConfigured ||
        SupabaseService.currentAuthUser == null) {
      return;
    }

    _currentUser = currentUser;
    final usersById = <String, User>{
      for (final user in knownUsers) user.id: user,
      currentUser.id: currentUser,
    };
    try {
      final rows = await SupabaseService.client
          .from('rides')
          .select()
          .order('departure_time');
      _rides = rows.map((row) {
        final driverId = row['driver_id'] as String;
        final driver = usersById[driverId] ??
            User(
              id: driverId,
              name: 'Hummrah user',
              phone: '',
              rating: 0,
            );
        return Ride.fromJson(row, driver: driver);
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Supabase loadRides error: $e');
    }
  }

  /// Syncs updated profile details for the logged-in user.
  void updateCurrentUser(User user) {
    _currentUser = user;
    for (var i = 0; i < _rides.length; i++) {
      final ride = _rides[i];
      if (ride.driver.id == user.id) {
        _rides[i] = Ride(
          id: ride.id,
          driver: user,
          from: ride.from,
          to: ride.to,
          dateTime: ride.dateTime,
          totalSeats: ride.totalSeats,
          seatsLeft: ride.seatsLeft,
          pricePerSeat: ride.pricePerSeat,
          notes: ride.notes,
          status: ride.status,
          womenOnly: ride.womenOnly,
        );
      }
    }
    notifyListeners();
  }

  List<Ride> get allRides => List.unmodifiable(_rides);

  /// Rides posted by the currently logged-in user.
  List<Ride> get myPostedRides {
    final list = _rides
        .where((ride) => ride.driver.id == _currentUser.id)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
  }

  /// Completed or cancelled rides where the current user was the driver.
  List<Ride> get myPastDriverRides {
    final list = _rides
        .where((ride) =>
            ride.driver.id == _currentUser.id &&
            (ride.status == RideStatus.completed ||
                ride.status == RideStatus.cancelled))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return list;
  }

  /// Completed or cancelled rides where the current user had an accepted booking.
  List<Ride> get myPastPassengerRides {
    final acceptedRideIds = _requests
        .where((req) =>
            req.passenger.id == _currentUser.id &&
            req.status == RequestStatus.accepted)
        .map((req) => req.rideId)
        .toSet();

    final list = _rides
        .where((ride) =>
            acceptedRideIds.contains(ride.id) &&
            (ride.status == RideStatus.completed ||
                ride.status == RideStatus.cancelled))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return list;
  }

  int get ridesOfferedCount => myPostedRides.length;

  int get ridesTakenCount => _requests
      .where((req) =>
          req.passenger.id == _currentUser.id &&
          req.status == RequestStatus.accepted)
      .length;

  /// Rides the current user posted OR has an accepted booking on (upcoming or active).
  List<Ride> get myUpcomingRides {
    final acceptedRideIds = _requests
        .where((req) =>
            req.passenger.id == _currentUser.id &&
            req.status == RequestStatus.accepted)
        .map((req) => req.rideId)
        .toSet();

    final list = _rides
        .where((ride) =>
            (ride.status == RideStatus.upcoming ||
                ride.status == RideStatus.active) &&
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

  /// All requests submitted for a specific ride (driver view), excluding blocked users.
  List<RideRequest> requestsForRide(String rideId) {
    final list = _requests
        .where((req) =>
            req.rideId == rideId && !(isUserBlocked?.call(req.passenger.id) ?? false))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Accepted passenger requests for a ride.
  List<RideRequest> acceptedRequestsForRide(String rideId) {
    return _requests
        .where((req) =>
            req.rideId == rideId && req.status == RequestStatus.accepted)
        .toList();
  }

  int pendingRequestCount(String rideId) {
    return _requests
        .where((req) =>
            req.rideId == rideId &&
            req.status == RequestStatus.pending &&
            !(isUserBlocked?.call(req.passenger.id) ?? false))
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

  /// Search rides by optional origin, destination, date, and women-only filter.
  /// Blocked drivers are automatically excluded.
  List<Ride> searchRides({
    String from = '',
    String to = '',
    DateTime? date,
    bool womenOnly = false,
  }) {
    final fromQuery = from.trim().toLowerCase();
    final toQuery = to.trim().toLowerCase();

    final list = _rides.where((ride) {
      if (ride.status != RideStatus.upcoming) return false;
      if (isUserBlocked?.call(ride.driver.id) ?? false) return false;
      if (womenOnly && !ride.womenOnly) return false;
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
  Future<Ride> postRide({
    required String from,
    required String to,
    required DateTime dateTime,
    required int totalSeats,
    required int pricePerSeat,
    String notes = '',
    bool womenOnly = false,
    String routePolyline = '',
  }) async {
    if ((_currentUser.role != UserRole.driver &&
            _currentUser.role != UserRole.both) ||
        _currentUser.driverStatus != DriverStatus.verified) {
      throw StateError('Only approved drivers can post rides.');
    }
    var ride = Ride(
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
      womenOnly: womenOnly,
      routePolyline: routePolyline,
    );
    if (SupabaseService.isConfigured &&
        SupabaseService.currentAuthUser != null) {
      final row = await SupabaseService.client
          .from('rides')
          .insert(ride.toJson())
          .select()
          .single();
      ride = Ride.fromJson(row, driver: _currentUser);
    }
    _rides.insert(0, ride);
    onRidePosted?.call(ride);
    notifyListeners();
    return ride;
  }

  /// Creates a pending request to join a ride. Returns an error message or null on success.
  String? requestToJoin(String rideId, {String pickupNote = ''}) {
    final ride = getRideById(rideId);
    if (ride == null) return 'Ride not found.';
    if (isUserBlocked?.call(ride.driver.id) ?? false) {
      return 'You cannot request a ride from a blocked user.';
    }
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

  /// Driver accepts a pending request, decreases seatsLeft by 1, and generates a 4-digit PIN.
  String? acceptRequest(String requestId) {
    final request = _findRequest(requestId);
    if (request == null) return 'Request not found.';
    if (request.status != RequestStatus.pending) {
      return 'Request is no longer pending.';
    }
    if (isUserBlocked?.call(request.passenger.id) ?? false) {
      return 'This user is blocked.';
    }

    final ride = getRideById(request.rideId);
    if (ride == null) return 'Ride not found.';
    if (ride.isFull) return 'No seats left on this ride.';

    request.status = RequestStatus.accepted;
    request.pickupPin = (1000 + _random.nextInt(9000)).toString();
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

  /// Driver starts an upcoming ride (switches status to active).
  String? startRide(String rideId) {
    final ride = getRideById(rideId);
    if (ride == null) return 'Ride not found.';
    if (!isUserDriver(ride)) return 'Only the driver can start this ride.';
    if (ride.status != RideStatus.upcoming) return 'Ride cannot be started.';

    ride.status = RideStatus.active;
    notifyListeners();
    return null;
  }

  /// Driver confirms passenger pickup using the passenger's 4-digit PIN.
  String? verifyPickupPin(String requestId, String enteredPin) {
    final request = _findRequest(requestId);
    if (request == null) return 'Booking not found.';
    if (request.status != RequestStatus.accepted) {
      return 'Only accepted passengers have a pickup PIN.';
    }
    if (request.pickupPin == null || request.pickupPin != enteredPin.trim()) {
      return 'Incorrect PIN. Please ask the passenger for their 4-digit PIN.';
    }
    request.isPickedUp = true;
    notifyListeners();
    return null;
  }

  /// Driver ends an active/upcoming ride, marks it completed, and fires hooks.
  String? endRide(String rideId) {
    final ride = getRideById(rideId);
    if (ride == null) return 'Ride not found.';
    if (!isUserDriver(ride)) return 'Only the driver can end this ride.';
    if (ride.status == RideStatus.completed) return 'Ride already completed.';

    ride.status = RideStatus.completed;
    onRideEnded?.call(ride);
    notifyListeners();
    return null;
  }

  /// Clears in-memory rides & requests on logout / account deletion.
  void resetState() {
    _currentUser = const User(id: '', name: 'Guest', phone: '', rating: 0);
    _rides = [];
    _requests = [];
    notifyListeners();
  }

  RideRequest? _findRequest(String requestId) {
    for (final req in _requests) {
      if (req.id == requestId) return req;
    }
    return null;
  }
}
