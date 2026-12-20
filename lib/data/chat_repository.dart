import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../models/user.dart';

/// In-memory repository for ride group chats, messages, and unread counts.
class ChatRepository extends ChangeNotifier {
  ChatRepository();

  final Map<String, List<ChatMessage>> _messagesByRide = {};
  final Map<String, int> _unreadCounts = {};
  final Map<String, Set<String>> _participantsByRide = {};
  final Random _random = Random();
  String? _activeRideId;
  int _nextMessageId = 100;

  /// Optional callback invoked when a new incoming message arrives from another user.
  void Function({
    required String rideId,
    required String senderName,
    required String messageText,
  })? onIncomingMessage;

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

}
