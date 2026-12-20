/// Represents a user-submitted safety report against another user.
class UserReport {
  const UserReport({
    required this.id,
    required this.reportedUserId,
    required this.reporterUserId,
    required this.reason,
    this.details = '',
    required this.createdAt,
  });

  final String id;
  final String reportedUserId;
  final String reporterUserId;
  final String reason;
  final String details;
  final DateTime createdAt;
}
