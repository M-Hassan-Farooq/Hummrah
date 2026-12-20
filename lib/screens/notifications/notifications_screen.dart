import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/notification_repository.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_notification.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/notification_tile.dart';
import '../driver/ride_requests_screen.dart';
import '../messages/ride_chat_screen.dart';
import '../passenger/my_bookings_screen.dart';
import '../passenger/ride_details_screen.dart';
import '../profile/ride_history_screen.dart';

/// Displays in-app notifications grouped by Today and Earlier.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return now.year == dt.year && now.month == dt.month && now.day == dt.day;
  }

  void _handleNotificationTap(
    BuildContext context,
    AppNotification notification,
  ) {
    final notificationRepo = context.read<NotificationRepository>();
    final rideRepo = context.read<RideRepository>();
    notificationRepo.markAsRead(notification.id);

    switch (notification.type) {
      case NotificationType.requestReceived:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => RideRequestsScreen(rideId: notification.rideId),
          ),
        );
      case NotificationType.requestAccepted:
      case NotificationType.requestRejected:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const MyBookingsScreen(),
          ),
        );
      case NotificationType.newMessage:
      case NotificationType.rideReminder:
        if (rideRepo.canUserAccessChat(notification.rideId)) {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => RideChatScreen(rideId: notification.rideId),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => RideDetailsScreen(rideId: notification.rideId),
            ),
          );
        }
      case NotificationType.rateRide:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const RideHistoryScreen(),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationRepo = context.watch<NotificationRepository>();
    final all = notificationRepo.notifications;

    final today = all.where((n) => _isToday(n.timestamp)).toList();
    final earlier = all.where((n) => !_isToday(n.timestamp)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          if (notificationRepo.hasUnread)
            TextButton(
              onPressed: () {
                notificationRepo.markAllAsRead();
                AppSnackbar.showInfo(context, AppStrings.allNotificationsRead);
              },
              child: const Text(AppStrings.markAllRead),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => Future<void>.delayed(const Duration(milliseconds: 280)),
          child: all.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'No notifications yet',
                      subtitle:
                          'Updates about ride requests, messages, and reminders will appear here.',
                    ),
                  ],
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.horizontalPadding,
                    vertical: AppTheme.space12,
                  ),
                children: [
                  if (today.isNotEmpty) ...[
                    const _SectionHeader(label: 'Today'),
                    const SizedBox(height: 10),
                    ...today.map(
                      (notification) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: NotificationTile(
                          notification: notification,
                          onTap: () =>
                              _handleNotificationTap(context, notification),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (earlier.isNotEmpty) ...[
                    const _SectionHeader(label: 'Earlier'),
                    const SizedBox(height: 10),
                    ...earlier.map(
                      (notification) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: NotificationTile(
                          notification: notification,
                          onTap: () =>
                              _handleNotificationTap(context, notification),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}
