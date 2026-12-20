import 'package:flutter/foundation.dart';
import '../models/app_notification.dart';

/// In-memory repository for in-app notifications.
class NotificationRepository extends ChangeNotifier {
  NotificationRepository() {
    _seedInitialNotifications();
  }

  final List<AppNotification> _notifications = [];
  int _nextId = 100;

  void _seedInitialNotifications() {
    final now = DateTime.now();

    _notifications.addAll([
      AppNotification(
        id: 'notif_seed_1',
        type: NotificationType.requestReceived,
        title: 'New ride request',
        body: 'Sara Malik requested a seat on Islamabad (G-10) to Rawalpindi (Saddar).',
        rideId: 'ride_own_1',
        timestamp: now.subtract(const Duration(minutes: 45)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_seed_2',
        type: NotificationType.newMessage,
        title: 'New message from Ayesha Khan',
        body: 'Perfect, we will leave sharp at 7:00 AM via M-2.',
        rideId: 'ride_1',
        timestamp: now.subtract(const Duration(minutes: 25)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_seed_3',
        type: NotificationType.rideReminder,
        title: 'Upcoming ride tomorrow',
        body: 'Reminder: Islamabad to Lahore departs tomorrow at 7:00 AM.',
        rideId: 'ride_1',
        timestamp: now.subtract(const Duration(hours: 3)),
        isRead: true,
      ),
      AppNotification(
        id: 'notif_seed_4',
        type: NotificationType.requestAccepted,
        title: 'Request accepted',
        body: 'Ayesha Khan accepted your request for Islamabad to Lahore.',
        rideId: 'ride_1',
        timestamp: now.subtract(const Duration(days: 1, hours: 5)),
        isRead: true,
      ),
    ]);
    _sortNewestFirst();
  }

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
