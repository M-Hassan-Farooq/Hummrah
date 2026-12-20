import 'package:flutter/foundation.dart';
import '../models/app_notification.dart';

/// In-memory repository for in-app notifications.
class NotificationRepository extends ChangeNotifier {
  NotificationRepository();

  final List<AppNotification> _notifications = [];
  int _nextId = 100;

  /// All notifications sorted newest first.
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  bool get hasUnread => unreadCount > 0;

  /// Adds a new notification at the top of the list.
  AppNotification addNotification({
    required NotificationType type,
    required String title,
    required String body,
    required String rideId,
    DateTime? timestamp,
  }) {
    final notification = AppNotification(
      id: 'notif_${_nextId++}',
      type: type,
      title: title,
      body: body,
      rideId: rideId,
      timestamp: timestamp ?? DateTime.now(),
      isRead: false,
    );
    _notifications.insert(0, notification);
    _sortNewestFirst();
    notifyListeners();
    return notification;
  }

  /// Marks a single notification as read.
  void markAsRead(String notificationId) {
    for (final notification in _notifications) {
      if (notification.id == notificationId) {
        if (notification.isRead) return;
        notification.isRead = true;
        notifyListeners();
        return;
      }
    }
  }

  /// Marks every notification as read.
  void markAllAsRead() {
    var changed = false;
    for (final notification in _notifications) {
      if (!notification.isRead) {
        notification.isRead = true;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void _sortNewestFirst() {
    _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}
