import '../models/ride.dart';
import '../models/ride_request.dart';
import '../models/user.dart';

/// In-memory seed data for Pakistani carpool routes.
class MockData {
  MockData._();

  // Logged-in demo user
  static const User currentUser = User(
    id: 'user_me',
    name: 'Hassan Ali',
    phone: '+92 300 5551234',
    rating: 4.8,
    completedRides: 14,
  );

  // Additional mock users (drivers and passengers)
  static const User userAyesha = User(
    id: 'user_ayesha',
    name: 'Ayesha Khan',
    phone: '+92 321 4449876',
    rating: 4.9,
    completedRides: 32,
  );

  static const User userUsman = User(
    id: 'user_usman',
    name: 'Usman Tariq',
    phone: '+92 333 7776543',
    rating: 4.6,
    completedRides: 19,
  );

  static const User userBilal = User(
    id: 'user_bilal',
    name: 'Bilal Ahmed',
    phone: '+92 345 1112233',
    rating: 4.7,
    completedRides: 27,
  );

  static const User userSara = User(
    id: 'user_sara',
    name: 'Sara Malik',
    phone: '+92 312 8883344',
    rating: 4.9,
    completedRides: 11,
  );

  static List<Ride> initialRides() {
    final now = DateTime.now();
    DateTime at(int daysAhead, int hour, int minute) {
      return DateTime(now.year, now.month, now.day + daysAhead, hour, minute);
    }

    return [
      // Current user's own posted ride (has 2 seeded pending requests)
      Ride(
        id: 'ride_own_1',
        driver: currentUser,
        from: 'Islamabad (G-10)',
        to: 'Rawalpindi (Saddar)',
        dateTime: at(1, 8, 30),
        totalSeats: 3,
        seatsLeft: 3,
        pricePerSeat: 250,
        notes: 'AC car, leaving sharp at 8:30 AM from G-10 Markaz.',
        status: RideStatus.upcoming,
      ),
      // 7 rides from other drivers across Pakistani routes
      Ride(
        id: 'ride_1',
        driver: userAyesha,
        from: 'Islamabad',
        to: 'Lahore',
        dateTime: at(1, 7, 0),
        totalSeats: 3,
        seatsLeft: 2,
        pricePerSeat: 1800,
        notes: 'Motorway M-2 route. Light luggage only, please.',
        status: RideStatus.upcoming,
      ),
      Ride(
        id: 'ride_2',
        driver: userUsman,
        from: 'Rawalpindi',
        to: 'Air University Islamabad',
        dateTime: at(1, 7, 45),
        totalSeats: 3,
        seatsLeft: 1,
        pricePerSeat: 200,
        notes: 'Daily morning commute via Kashmir Highway.',
        status: RideStatus.upcoming,
      ),
      Ride(
        id: 'ride_3',
        driver: userBilal,
        from: 'Lahore (Gulberg)',
        to: 'Multan',
        dateTime: at(2, 9, 0),
        totalSeats: 3,
        seatsLeft: 3,
        pricePerSeat: 1600,
        notes: 'Comfortable sedan with AC. One short rest stop.',
        status: RideStatus.upcoming,
      ),
      Ride(
        id: 'ride_4',
        driver: userSara,
        from: 'Karachi (Clifton)',
        to: 'Hyderabad',
        dateTime: at(2, 10, 30),
        totalSeats: 2,
        seatsLeft: 0,
        pricePerSeat: 1200,
        notes: 'Highway M-9 route. No smoking.',
        status: RideStatus.upcoming,
      ),
      Ride(
        id: 'ride_5',
        driver: userAyesha,
        from: 'Islamabad',
        to: 'Peshawar',
        dateTime: at(3, 8, 0),
        totalSeats: 3,
        seatsLeft: 2,
        pricePerSeat: 1400,
        notes: 'Motorway M-1. Pickup available near Faizabad.',
        status: RideStatus.upcoming,
      ),
      Ride(
        id: 'ride_6',
        driver: userUsman,
        from: 'Faisalabad',
        to: 'Lahore',
        dateTime: at(3, 16, 0),
        totalSeats: 3,
        seatsLeft: 3,
        pricePerSeat: 900,
        notes: 'Flexible on pickup near Kohinoor City.',
        status: RideStatus.upcoming,
      ),
      Ride(
        id: 'ride_7',
        driver: userBilal,
        from: 'Islamabad (F-7)',
        to: 'Abbottabad',
        dateTime: at(4, 6, 30),
        totalSeats: 4,
        seatsLeft: 2,
        pricePerSeat: 1100,
        notes: 'Early morning departure via Hazara Motorway.',
        status: RideStatus.upcoming,
      ),
    ];
  }

  static List<RideRequest> initialRequests() {
    final now = DateTime.now();
    return [
      // Seeded pending requests on the current user's own posted ride
      RideRequest(
        id: 'req_seed_1',
        rideId: 'ride_own_1',
        passenger: userAyesha,
        pickupNote: 'I can wait near G-10 Markaz bank square.',
        status: RequestStatus.pending,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      RideRequest(
        id: 'req_seed_2',
        rideId: 'ride_own_1',
        passenger: userSara,
        pickupNote: 'Heading to Saddar metro station, one backpack only.',
        status: RequestStatus.pending,
        createdAt: now.subtract(const Duration(minutes: 45)),
      ),
      // Seeded accepted booking on another driver's ride so Home shows it too
      RideRequest(
        id: 'req_seed_3',
        rideId: 'ride_1',
        passenger: currentUser,
        pickupNote: 'Pickup from Zero Point interchange.',
        status: RequestStatus.accepted,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ];
  }
}

/// Simple formatting helpers without needing external packages.
class Formatters {
  Formatters._();

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static String formatDate(DateTime dt) {
    final dayName = _weekdays[dt.weekday - 1];
    final monthName = _months[dt.month - 1];
    return '$dayName, ${dt.day} $monthName';
  }

  static String formatTime(DateTime dt) {
    final hour24 = dt.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  static String formatDateTime(DateTime dt) {
    return '${formatDate(dt)} · ${formatTime(dt)}';
  }

  static String formatPrice(int amount) {
    final str = amount.toString();
    if (str.length <= 3) return 'Rs. $str';
    final buffer = StringBuffer();
    final remainder = str.length % 3;
    if (remainder > 0) {
      buffer.write(str.substring(0, remainder));
      buffer.write(',');
    }
    for (var i = remainder; i < str.length; i += 3) {
      buffer.write(str.substring(i, i + 3));
      if (i + 3 < str.length) buffer.write(',');
    }
    return 'Rs. $buffer';
  }
}
