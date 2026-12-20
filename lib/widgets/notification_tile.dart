import 'package:flutter/material.dart';
import '../utils/formatters.dart';
import '../models/app_notification.dart';
import '../theme/app_theme.dart';
import 'unread_badge.dart';

/// Displays a single notification with a type-specific icon and unread state.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  IconData get _icon {
    switch (notification.type) {
      case NotificationType.requestReceived:
        return Icons.person_add_alt_1_rounded;
      case NotificationType.requestAccepted:
        return Icons.check_circle_rounded;
      case NotificationType.requestRejected:
        return Icons.cancel_rounded;
      case NotificationType.newMessage:
        return Icons.chat_bubble_rounded;
      case NotificationType.rideReminder:
        return Icons.alarm_rounded;
      case NotificationType.rateRide:
        return Icons.star_rounded;
    }
  }

  Color get _iconBackground {
    switch (notification.type) {
      case NotificationType.requestReceived:
        return AppColors.primary.withValues(alpha: 0.14);
      case NotificationType.requestAccepted:
        return AppColors.primary;
      case NotificationType.requestRejected:
        return AppColors.error.withValues(alpha: 0.14);
      case NotificationType.newMessage:
        return AppColors.secondary.withValues(alpha: 0.18);
      case NotificationType.rideReminder:
        return AppColors.accent.withValues(alpha: 0.45);
      case NotificationType.rateRide:
        return AppColors.primary.withValues(alpha: 0.16);
    }
  }

  Color get _iconColor {
    switch (notification.type) {
      case NotificationType.requestReceived:
        return AppColors.primary;
      case NotificationType.requestAccepted:
        return AppColors.onPrimary;
      case NotificationType.requestRejected:
        return AppColors.error;
      case NotificationType.newMessage:
        return AppColors.secondary;
      case NotificationType.rideReminder:
        return AppColors.textPrimary;
      case NotificationType.rateRide:
        return AppColors.primary;
    }
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (now.year == dt.year && now.month == dt.month && now.day == dt.day) {
      return Formatters.formatTime(dt);
    }
    return Formatters.formatDate(dt);
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    return Material(
      color: isUnread
          ? AppColors.softSurface
          : AppColors.softSurface.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            border: Border.all(
              color: isUnread ? AppColors.primary.withValues(alpha: 0.45) : AppColors.accent,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _icon,
                  size: 20,
                  color: _iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight:
                                  isUnread ? FontWeight.w700 : FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTimestamp(notification.timestamp),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            notification.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textHint,
                              height: 1.35,
                            ),
                          ),
                        ),
                        if (isUnread) ...[
                          const SizedBox(width: 8),
                          const UnreadDot(size: 8),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
