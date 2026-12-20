/// Represents a single message inside a ride's group chat.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.rideId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isSystem = false,
  });

  final String id;
  final String rideId;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isSystem;
}
