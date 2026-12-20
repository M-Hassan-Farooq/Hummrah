import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/chat_repository.dart';
import '../../data/mock_data.dart';
import '../../data/notification_repository.dart';
import '../../data/ride_repository.dart';
import '../../models/chat_message.dart';
import '../../models/ride.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/unread_badge.dart';
import '../notifications/notifications_screen.dart';
import 'ride_chat_screen.dart';

/// Displays all ride group chats the current user is allowed to access.
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  String _formatLastMessageTime(DateTime dt) {
    final now = DateTime.now();
    final isToday =
        now.year == dt.year && now.month == dt.month && now.day == dt.day;
    if (isToday) return Formatters.formatTime(dt);

    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = yesterday.year == dt.year &&
        yesterday.month == dt.month &&
        yesterday.day == dt.day;
    if (isYesterday) return 'Yesterday';

    return Formatters.formatDate(dt);
  }

  @override
  Widget build(BuildContext context) {
    final rideRepo = context.watch<RideRepository>();
    final chatRepo = context.watch<ChatRepository>();
    final notificationRepo = context.watch<NotificationRepository>();

    // Strictly rides where the user is the driver or has an ACCEPTED booking.
    final chatRides = List<Ride>.from(rideRepo.accessibleChatRides);

    // Sort by most recent message timestamp (fallback to ride date/time).
    chatRides.sort((a, b) {
      final lastA = chatRepo.lastMessageForRide(a.id)?.timestamp ?? a.dateTime;
      final lastB = chatRepo.lastMessageForRide(b.id)?.timestamp ?? b.dateTime;
      return lastB.compareTo(lastA);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Notifications',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    color: AppColors.primary,
                    size: 26,
                  ),
                  if (notificationRepo.hasUnread)
                    const Positioned(
                      right: -1,
                      top: -1,
                      child: UnreadDot(size: 10),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: chatRides.isEmpty
            ? const EmptyState(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'No chats yet',
                subtitle: 'No chats yet. Chats open once a ride request is accepted.',
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.horizontalPadding,
                  vertical: 12,
                ),
                itemCount: chatRides.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final ride = chatRides[index];
                  final lastMessage = chatRepo.lastMessageForRide(ride.id);
                  final unreadCount = chatRepo.unreadCountForRide(ride.id);

                  return _ChatListRow(
                    ride: ride,
                    lastMessage: lastMessage,
                    unreadCount: unreadCount,
                    formattedTime: lastMessage != null
                        ? _formatLastMessageTime(lastMessage.timestamp)
                        : '',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => RideChatScreen(rideId: ride.id),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}

class _ChatListRow extends StatelessWidget {
  const _ChatListRow({
    required this.ride,
    required this.lastMessage,
    required this.unreadCount,
    required this.formattedTime,
    required this.onTap,
  });

  final Ride ride;
  final ChatMessage? lastMessage;
  final int unreadCount;
  final String formattedTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final previewText = lastMessage != null
        ? lastMessage!.text
        : 'No messages yet. Say Assalam-o-Alaikum!';
    final hasUnread = unreadCount > 0;

    return Material(
      color: AppColors.softSurface,
      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            border: Border.all(
              color: hasUnread
                  ? AppColors.primary.withValues(alpha: 0.45)
                  : AppColors.accent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.directions_car_rounded,
                  color: AppColors.onPrimary,
                  size: 24,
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
                            '${ride.from} to ${ride.to}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (formattedTime.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: hasUnread
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: hasUnread
                                  ? AppColors.primary
                                  : AppColors.textHint,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      Formatters.formatDate(ride.dateTime),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            previewText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: hasUnread
                                  ? AppColors.textPrimary
                                  : AppColors.textHint,
                            ),
                          ),
                        ),
                        if (hasUnread) ...[
                          const SizedBox(width: 8),
                          UnreadBadge(count: unreadCount),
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
