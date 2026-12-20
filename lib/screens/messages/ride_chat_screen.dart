import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/chat_repository.dart';
import '../../data/mock_data.dart';
import '../../data/ride_repository.dart';
import '../../models/ride.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chat_input_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/message_bubble.dart';
import 'participants_sheet.dart';

/// Group chat screen for a specific ride (driver + accepted passengers only).
class RideChatScreen extends StatefulWidget {
  const RideChatScreen({
    super.key,
    required this.rideId,
  });

  final String rideId;

  @override
  State<RideChatScreen> createState() => _RideChatScreenState();
}

class _RideChatScreenState extends State<RideChatScreen> {
  final ScrollController _scrollController = ScrollController();
  ChatRepository? _chatRepo;
  int _lastRenderedMessageCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _chatRepo = context.read<ChatRepository>();
      _chatRepo!.setActiveRideId(widget.rideId);
      _chatRepo!.markChatAsRead(widget.rideId);
      _scrollToBottom(jump: true);
    });
  }

  @override
  void dispose() {
    _chatRepo?.setActiveRideId(null);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDateSeparator(DateTime dt) {
    final now = DateTime.now();
    if (_isSameDay(now, dt)) return 'Today';
    final yesterday = now.subtract(const Duration(days: 1));
    if (_isSameDay(yesterday, dt)) return 'Yesterday';
    return Formatters.formatDate(dt);
  }

  User _pickAutoResponder(RideRepository rideRepo, Ride ride) {
    final meId = rideRepo.currentUser.id;
    final participants = rideRepo.participantsForRide(ride.id);
    for (final user in participants) {
      if (user.id != meId) return user;
    }
    // Fallback mock participant when driver sends a message before accepting anyone.
    return MockData.userAyesha;
  }

  void _handleSend(String text, Ride ride) {
    final rideRepo = context.read<RideRepository>();
    final chatRepo = context.read<ChatRepository>();

    chatRepo.sendMessage(
      rideId: ride.id,
      senderId: rideRepo.currentUser.id,
      text: text,
    );
    _scrollToBottom();

    // Schedule a friendly mock reply ~2 seconds later.
    final responder = _pickAutoResponder(rideRepo, ride);
    chatRepo.scheduleAutoReply(
      rideId: ride.id,
      responder: responder,
    );
  }

  void _showReportSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(
                    Icons.flag_outlined,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Report message',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Message reported for review.'),
                        ),
                      );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rideRepo = context.watch<RideRepository>();
    final chatRepo = context.watch<ChatRepository>();
    final ride = rideRepo.getRideById(widget.rideId);

    if (ride == null || !rideRepo.canUserAccessChat(ride.id)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ride Chat')),
        body: const EmptyState(
          icon: Icons.lock_outline_rounded,
          title: 'Chat unavailable',
          subtitle:
              'Only the driver and accepted passengers can view this ride chat.',
        ),
      );
    }

    final participants = rideRepo.participantsForRide(ride.id);
    final messages = chatRepo.messagesForRide(ride.id);
    final routeTitle = '${ride.from} to ${ride.to}';
    final isCompleted = ride.status == RideStatus.completed;

    if (messages.length > _lastRenderedMessageCount) {
      _lastRenderedMessageCount = messages.length;
      _scrollToBottom();
    } else {
      _lastRenderedMessageCount = messages.length;
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            ParticipantsSheet.show(
              context,
              routeTitle: routeTitle,
              driverId: ride.driver.id,
              currentUserId: rideRepo.currentUser.id,
              participants: participants,
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  routeTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${participants.length} participant${participants.length == 1 ? '' : 's'} · Tap for info',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const EmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'No messages yet',
                    subtitle: 'Send a message to coordinate pickup details.',
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final showDateSeparator = index == 0 ||
                          !_isSameDay(
                            messages[index - 1].timestamp,
                            message.timestamp,
                          );

                      final isMe = message.senderId == rideRepo.currentUser.id;
                      final sender = message.isSystem
                          ? null
                          : rideRepo.getUserById(message.senderId);

                      return Column(
                        children: [
                          if (showDateSeparator)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.softSurface,
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(color: AppColors.accent),
                                  ),
                                  child: Text(
                                    _formatDateSeparator(message.timestamp),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          MessageBubble(
                            message: message,
                            isMe: isMe,
                            senderName: sender?.name ??
                                (message.isSystem ? null : 'Participant'),
                            onLongPress:
                                message.isSystem ? null : _showReportSheet,
                          ),
                        ],
                      );
                    },
                  ),
          ),
          if (isCompleted)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.softSurface,
                border: Border(
                  top: BorderSide(color: AppColors.accent),
                ),
              ),
              child: const SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.textHint,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'This ride has ended',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ChatInputBar(
              onSend: (text) => _handleSend(text, ride),
            ),
        ],
      ),
    );
  }
}
