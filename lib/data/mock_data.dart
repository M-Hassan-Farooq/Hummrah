import '../models/emergency_contact.dart';
import '../models/review.dart';
import '../models/ride.dart';
import '../models/ride_request.dart';
import '../models/user.dart';
import '../models/vehicle.dart';

/// In-memory seed data for Pakistani carpool routes.
class MockData {
  MockData._();

  // Logged-in demo user
  static const User currentUser = User(
    id: 'user_me',
    name: 'Hassan Ali',
    phone: '+92 300 5551234',
    email: 'hassan.ali@rideshare.pk',
    rating: 4.8,
    ratingAverage: 4.8,
    ratingCount: 2,
    completedRides: 14,
    bio: 'Daily commuter between Islamabad and Rawalpindi. Friendly and punctual.',
    gender: 'Male',
    verified: true,
    memberSince: 'Aug 2024',
  );

  // Additional mock users (drivers and passengers)
  static const User userAyesha = User(
    id: 'user_ayesha',
    name: 'Ayesha Khan',
    phone: '+92 321 4449876',
    email: 'ayesha.khan@rideshare.pk',
    rating: 4.9,
    ratingAverage: 4.9,
    ratingCount: 2,
    completedRides: 32,
    bio: 'Software engineer commuting weekly on M-2. Non-smoking car with AC.',
    gender: 'Female',
    verified: true,
    memberSince: 'May 2024',
  );

  static const User userUsman = User(
    id: 'user_usman',
    name: 'Usman Tariq',
    phone: '+92 333 7776543',
    email: 'usman.tariq@rideshare.pk',
    rating: 4.6,
    ratingAverage: 4.6,
    ratingCount: 1,
    completedRides: 19,
    bio: 'University lecturer heading to Islamabad every morning.',
    gender: 'Male',
    verified: true,
    memberSince: 'Nov 2024',
  );

  static const User userBilal = User(
    id: 'user_bilal',
    name: 'Bilal Ahmed',
    phone: '+92 345 1112233',
    email: 'bilal.ahmed@rideshare.pk',
    rating: 4.7,
    ratingAverage: 4.7,
    ratingCount: 1,
    completedRides: 27,
    bio: 'Love road trips across Punjab. Safe and smooth driving.',
    gender: 'Male',
    verified: false,
    memberSince: 'Sep 2024',
  );

  static const User userSara = User(
    id: 'user_sara',
    name: 'Sara Malik',
    phone: '+92 312 8883344',
    email: 'sara.malik@rideshare.pk',
    rating: 4.9,
    ratingAverage: 4.9,
    ratingCount: 1,
    completedRides: 11,
    bio: 'Frequent traveller. Prefer quiet and punctual rides.',
    gender: 'Female',
    verified: true,
    memberSince: 'Dec 2024',
  );

  static List<User> allSeedUsers() => [
        currentUser,
        userAyesha,
        userUsman,
        userBilal,
        userSara,
      ];

  static Map<String, Vehicle> initialVehicles() {
    return {
      userAyesha.id: const Vehicle(
        makeModel: 'Honda Civic 2022',
        color: 'Pearl White',
        plateNumber: 'LEA-22-4812',
        seats: 4,
      ),
      userUsman.id: const Vehicle(
        makeModel: 'Toyota Corolla Altis 2020',
        color: 'Silver',
        plateNumber: 'RWP-20-7731',
        seats: 4,
      ),
      userBilal.id: const Vehicle(
        makeModel: 'Suzuki Cultus 2021',
        color: 'Graphite Grey',
        plateNumber: 'LHR-21-5093',
        seats: 3,
      ),
      userSara.id: const Vehicle(
        makeModel: 'Kia Picanto 2023',
        color: 'Sky Blue',
        plateNumber: 'KHI-23-1184',
        seats: 3,
      ),
    };
  }

  static List<Review> initialReviews() {
    final now = DateTime.now();
    return [
      Review(
        id: 'rev_seed_1',
        rideId: 'ride_old_1',
        fromUserId: userAyesha.id,
        fromUserName: userAyesha.name,
        toUserId: currentUser.id,
        rating: 5,
        tags: const ['Punctual', 'Friendly'],
        comment: 'Hassan arrived right on time and was very polite throughout.',
        createdAt: now.subtract(const Duration(days: 6)),
      ),
      Review(
        id: 'rev_seed_2',
        rideId: 'ride_old_2',
        fromUserId: userUsman.id,
        fromUserName: userUsman.name,
        toUserId: currentUser.id,
        rating: 5,
        tags: const ['Good conversation', 'Punctual'],
        comment: 'Smooth ride sharing experience, would definitely ride again.',
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      Review(
        id: 'rev_seed_3',
        rideId: 'ride_old_3',
        fromUserId: currentUser.id,
        fromUserName: currentUser.name,
        toUserId: userAyesha.id,
        rating: 5,
        tags: const ['Safe driving', 'Clean car'],
        comment: 'Very clean car and careful motorway driving.',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Review(
        id: 'rev_seed_4',
        rideId: 'ride_old_4',
        fromUserId: userSara.id,
        fromUserName: userSara.name,
        toUserId: userAyesha.id,
        rating: 5,
        tags: const ['Punctual', 'Friendly', 'Clean car'],
        comment: 'Felt super safe and comfortable. Highly recommended!',
        createdAt: now.subtract(const Duration(days: 9)),
      ),
      Review(
        id: 'rev_seed_5',
        rideId: 'ride_old_5',
        fromUserId: userBilal.id,
        fromUserName: userBilal.name,
        toUserId: userUsman.id,
        rating: 5,
        tags: const ['Punctual', 'Safe driving'],
        comment: 'Always on schedule for the morning commute.',
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      Review(
        id: 'rev_seed_6',
        rideId: 'ride_old_6',
        fromUserId: userUsman.id,
        fromUserName: userUsman.name,
        toUserId: userBilal.id,
        rating: 4,
        tags: const ['Friendly', 'Good conversation'],
        comment: 'Nice trip overall, left just 5 minutes after scheduled time.',
        createdAt: now.subtract(const Duration(days: 11)),
      ),
      Review(
        id: 'rev_seed_7',
        rideId: 'ride_old_7',
        fromUserId: userAyesha.id,
        fromUserName: userAyesha.name,
        toUserId: userSara.id,
        rating: 5,
        tags: const ['Punctual', 'Friendly'],
        comment: 'Great passenger and easy to coordinate pickup with.',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
    ];
  }

  static List<EmergencyContact> initialEmergencyContacts() => const [
        EmergencyContact(
          id: 'ec_seed_1',
          name: 'Tariq Ali',
          phone: '+92 301 2345678',
          relationship: 'Brother',
        ),
      ];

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
        womenOnly: false,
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
        womenOnly: true,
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
        womenOnly: true,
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
      // Seeded completed rides so Ride History is populated on first launch
      Ride(
        id: 'ride_past_driver',
        driver: currentUser,
        from: 'Islamabad (F-10)',
        to: 'Rawalpindi (Bahria Town)',
        dateTime: at(-2, 18, 0),
        totalSeats: 3,
        seatsLeft: 2,
        pricePerSeat: 300,
        notes: 'Evening return commute.',
        status: RideStatus.completed,
      ),
      Ride(
        id: 'ride_past_passenger',
        driver: userAyesha,
        from: 'Lahore (Model Town)',
        to: 'Islamabad',
        dateTime: at(-4, 9, 0),
        totalSeats: 3,
        seatsLeft: 1,
        pricePerSeat: 1750,
        notes: 'Smooth motorway trip.',
        status: RideStatus.completed,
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
      // Seeded accepted booking on another driver's ride so Home & PIN show it
      RideRequest(
        id: 'req_seed_3',
        rideId: 'ride_1',
        passenger: currentUser,
        pickupNote: 'Pickup from Zero Point interchange.',
        status: RequestStatus.accepted,
        createdAt: now.subtract(const Duration(hours: 5)),
        pickupPin: '4829',
      ),
      // Seeded accepted booking on past driver ride (for rating passenger)
      RideRequest(
        id: 'req_seed_past_driver',
        rideId: 'ride_past_driver',
        passenger: userUsman,
        pickupNote: 'Near F-10 Markaz signal.',
        status: RequestStatus.accepted,
        createdAt: now.subtract(const Duration(days: 3)),
        pickupPin: '7314',
        isPickedUp: true,
      ),
      // Seeded accepted booking on past passenger ride (for rating driver)
      RideRequest(
        id: 'req_seed_past_passenger',
        rideId: 'ride_past_passenger',
        passenger: currentUser,
        pickupNote: 'Model Town link road.',
        status: RequestStatus.accepted,
        createdAt: now.subtract(const Duration(days: 5)),
        pickupPin: '2950',
        isPickedUp: true,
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
