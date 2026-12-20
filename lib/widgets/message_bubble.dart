import 'package:flutter/material.dart';
import '../utils/formatters.dart';
import '../models/chat_message.dart';
import '../theme/app_theme.dart';

/// Renders a single chat message bubble or centered system message.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.senderName,
    this.onLongPress,
  });

  final ChatMessage message;
  final bool isMe;
  final String? senderName;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              message.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textHint,
              ),
            ),
          ),
        ),
      );
    }

    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.74;
    final bubbleColor = isMe ? AppColors.primary : AppColors.softSurface;
    final textColor = isMe ? AppColors.onPrimary : AppColors.textPrimary;
    final metaColor = isMe
        ? AppColors.onPrimary.withValues(alpha: 0.8)
        : AppColors.textHint;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          child: GestureDetector(
            onLongPress: onLongPress,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(AppTheme.borderRadius),
                  topRight: const Radius.circular(AppTheme.borderRadius),
                  bottomLeft: Radius.circular(isMe ? AppTheme.borderRadius : 4),
                  bottomRight: Radius.circular(isMe ? 4 : AppTheme.borderRadius),
                ),
                border: isMe ? null : Border.all(color: AppColors.accent),
              ),
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe && senderName != null && senderName!.isNotEmpty) ...[
                    Text(
                      senderName!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: textColor,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.formatTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 10.5,
                      color: metaColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
