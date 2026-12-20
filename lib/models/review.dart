/// Represents a rating and review left by one user for another after a ride.
class Review {
  const Review({
    required this.id,
    required this.rideId,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.rating,
    this.tags = const [],
    this.comment = '',
    required this.createdAt,
  });

  final String id;
  final String rideId;
  final String fromUserId;
  final String fromUserName;
  final String toUserId;
  final int rating; // 1 to 5
  final List<String> tags;
  final String comment;
  final DateTime createdAt;
}
