/// Types of in-app notifications.
enum NotificationType {
  requestReceived,
  requestAccepted,
  requestRejected,
  newMessage,
  rideReminder,
  rateRide,
}

/// Represents a single in-app notification for the current user.
class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.rideId,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String rideId;
  final DateTime timestamp;
  bool isRead;
}
