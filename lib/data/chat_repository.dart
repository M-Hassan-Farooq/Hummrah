import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../models/user.dart';
import 'mock_data.dart';

/// In-memory repository for ride group chats, messages, and unread counts.
class ChatRepository extends ChangeNotifier {
  ChatRepository() {
    _seedInitialChats();
  }

  final Map<String, List<ChatMessage>> _messagesByRide = {};
  final Map<String, int> _unreadCounts = {};
  final Map<String, Set<String>> _participantsByRide = {};
  final List<Timer> _pendingTimers = [];
  final Random _random = Random();
  String? _activeRideId;
  int _nextMessageId = 100;

  static const List<String> _cannedReplies = [
    'Sounds good, see you there!',
    'Got it, thanks for the update.',
    'Sure, I will be on time at the pickup point.',
    'Okay perfect, let me know when you leave.',
    'Thanks! Looking forward to the ride.',
    'Noted, safe travels and see you soon.',
  ];

  /// Optional callback invoked when a new incoming message arrives from another user.
  void Function({
    required String rideId,
    required String senderName,
    required String messageText,
  })? onIncomingMessage;

  void _seedInitialChats() {
    final now = DateTime.now();

    // Seed Chat 1: ride_1 (Islamabad -> Lahore, user is accepted passenger)
    _participantsByRide['ride_1'] = {
      MockData.userAyesha.id,
      MockData.currentUser.id,
    };
    _messagesByRide['ride_1'] = [
      ChatMessage(
        id: 'msg_seed_1',
        rideId: 'ride_1',
        senderId: 'system',
        text: 'Ride posted',
        timestamp: now.subtract(const Duration(days: 1, hours: 6)),
        isSystem: true,
      ),
      ChatMessage(
        id: 'msg_seed_2',
        rideId: 'ride_1',
        senderId: 'system',
        text: "Hassan Ali's request was accepted",
        timestamp: now.subtract(const Duration(hours: 5)),
        isSystem: true,
      ),
      ChatMessage(
        id: 'msg_seed_3',
        rideId: 'ride_1',
        senderId: MockData.userAyesha.id,
        text: 'Assalam-o-Alaikum Hassan! Zero Point interchange works great for pickup.',
        timestamp: now.subtract(const Duration(hours: 4, minutes: 30)),
      ),
      ChatMessage(
        id: 'msg_seed_4',
        rideId: 'ride_1',
        senderId: MockData.currentUser.id,
        text: 'Walaikum Assalam! Thanks, I will reach 10 minutes early.',
        timestamp: now.subtract(const Duration(hours: 4, minutes: 10)),
      ),
      ChatMessage(
        id: 'msg_seed_5',
        rideId: 'ride_1',
        senderId: MockData.userAyesha.id,
        text: 'Perfect, we will leave sharp at 7:00 AM via M-2.',
        timestamp: now.subtract(const Duration(minutes: 25)),
      ),
    ];
    _unreadCounts['ride_1'] = 1;

    // Seed Chat 2: ride_own_1 (Islamabad G-10 -> Rawalpindi Saddar, user is driver)
    _participantsByRide['ride_own_1'] = {
      MockData.currentUser.id,
    };
    _messagesByRide['ride_own_1'] = [
      ChatMessage(
        id: 'msg_seed_6',
        rideId: 'ride_own_1',
        senderId: 'system',
        text: 'Ride posted',
        timestamp: now.subtract(const Duration(days: 1, hours: 2)),
        isSystem: true,
      ),
      ChatMessage(
        id: 'msg_seed_7',
        rideId: 'ride_own_1',
        senderId: MockData.currentUser.id,
        text: 'Pickup will be right outside G-10 Markaz bank square.',
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
    ];
    _unreadCounts['ride_own_1'] = 0;
  }

  /// Tracks which chat screen is currently open so incoming messages stay read.
  void setActiveRideId(String? rideId) {
    _activeRideId = rideId;
  }

  /// Returns all messages for [rideId] ordered oldest to newest.
  List<ChatMessage> messagesForRide(String rideId) {
    final messages = _messagesByRide[rideId];
    if (messages == null) return const [];
    return List.unmodifiable(messages);
  }

  /// Returns the latest message for [rideId], or null if none exist.
  ChatMessage? lastMessageForRide(String rideId) {
    final messages = _messagesByRide[rideId];
    if (messages == null || messages.isEmpty) return null;
    return messages.last;
  }

  /// Unread message count for a single ride chat.
  int unreadCountForRide(String rideId) => _unreadCounts[rideId] ?? 0;

  /// Total unread messages across the given accessible [rideIds].
  int totalUnreadCountForRides(Iterable<String> rideIds) {
    var total = 0;
    for (final rideId in rideIds) {
      total += _unreadCounts[rideId] ?? 0;
    }
    return total;
  }

  /// Ensures a chat thread exists for [rideId] and registers the driver.
  void ensureChatForRide(String rideId, {required String driverId}) {
    _participantsByRide.putIfAbsent(rideId, () => <String>{}).add(driverId);
    _messagesByRide.putIfAbsent(rideId, () => <ChatMessage>[]);
    _unreadCounts.putIfAbsent(rideId, () => 0);
  }

  /// Adds a participant to the ride chat and optionally posts a system message.
  void addParticipantToChat({
    required String rideId,
    required String driverId,
    required String participantId,
    String? systemText,
  }) {
    ensureChatForRide(rideId, driverId: driverId);
    _participantsByRide[rideId]!.add(participantId);
    if (systemText != null && systemText.trim().isNotEmpty) {
      _appendMessage(
        ChatMessage(
          id: 'msg_${_nextMessageId++}',
          rideId: rideId,
          senderId: 'system',
          text: systemText.trim(),
          timestamp: DateTime.now(),
          isSystem: true,
        ),
        incrementUnread: false,
      );
    } else {
      notifyListeners();
    }
  }

  /// Posts a centered system message to [rideId].
  void addSystemMessage({
    required String rideId,
    required String text,
  }) {
    _messagesByRide.putIfAbsent(rideId, () => <ChatMessage>[]);
    _appendMessage(
      ChatMessage(
        id: 'msg_${_nextMessageId++}',
        rideId: rideId,
        senderId: 'system',
        text: text.trim(),
        timestamp: DateTime.now(),
        isSystem: true,
      ),
      incrementUnread: false,
    );
  }

  /// Sends a message from [senderId] in [rideId].
  void sendMessage({
    required String rideId,
    required String senderId,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _messagesByRide.putIfAbsent(rideId, () => <ChatMessage>[]);
    _appendMessage(
      ChatMessage(
        id: 'msg_${_nextMessageId++}',
        rideId: rideId,
        senderId: senderId,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
      incrementUnread: false,
    );
  }

  /// Schedules a canned reply from [responder] roughly 2 seconds later.
  void scheduleAutoReply({
    required String rideId,
    required User responder,
  }) {
    final timer = Timer(const Duration(seconds: 2), () {
      final replyText = _cannedReplies[_random.nextInt(_cannedReplies.length)];
      final isViewing = _activeRideId == rideId;

      _messagesByRide.putIfAbsent(rideId, () => <ChatMessage>[]);
      _appendMessage(
        ChatMessage(
          id: 'msg_${_nextMessageId++}',
          rideId: rideId,
          senderId: responder.id,
          text: replyText,
          timestamp: DateTime.now(),
        ),
        incrementUnread: !isViewing,
      );

      if (!isViewing) {
        onIncomingMessage?.call(
          rideId: rideId,
          senderName: responder.name,
          messageText: replyText,
        );
      }
    });
    _pendingTimers.add(timer);
  }

  /// Marks all messages in [rideId] as read.
  void markChatAsRead(String rideId) {
    final current = _unreadCounts[rideId] ?? 0;
    if (current == 0) return;
    _unreadCounts[rideId] = 0;
    notifyListeners();
  }

  void _appendMessage(ChatMessage message, {required bool incrementUnread}) {
    _messagesByRide.putIfAbsent(message.rideId, () => <ChatMessage>[]).add(
          message,
        );
    if (incrementUnread) {
      _unreadCounts[message.rideId] = (_unreadCounts[message.rideId] ?? 0) + 1;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    for (final timer in _pendingTimers) {
      timer.cancel();
    }
    _pendingTimers.clear();
    super.dispose();
  }
}
