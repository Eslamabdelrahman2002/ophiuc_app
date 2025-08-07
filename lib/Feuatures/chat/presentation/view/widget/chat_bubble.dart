import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.timestamp,
    this.showAvatar = false, // New property for avatar visibility
    this.avatarAsset, // New property for avatar image asset
  });

  final String message;
  final bool isMe;
  final String timestamp;
  final bool showAvatar;
  final String? avatarAsset;

  @override
  Widget build(BuildContext context) {
    // Determine chat bubble color based on sender
    final Color bubbleColor = isMe ? const Color(0xFF30A77A) : Colors.grey.withOpacity(0.1); // Teal for me, light grey for bot
    final Color textColor = isMe ? Colors.white : Colors.white;
    final Color timestampColor = isMe ? Colors.white70 : Colors.white;

    // Define border radius for uniform rounded corners
    final BorderRadius borderRadius = BorderRadius.circular(18); // Uniformly rounded as per image

    Widget messageContent = Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: borderRadius, // Apply uniform border radius
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end, // Timestamp aligned to the end
        children: [
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            timestamp,
            style: TextStyle(
              fontSize: 10,
              color: timestampColor,
            ),
          ),
        ],
      ),
    );

    Widget avatar = CircleAvatar(
      radius: 18, // Adjust avatar size
      backgroundImage: avatarAsset != null ? AssetImage(avatarAsset!) : null,
      backgroundColor: isMe ? Colors.blue.shade100 : Colors.grey.shade300, // Fallback background
      child: avatarAsset == null ? Icon(isMe ? Icons.person : Icons.android, color: Colors.white) : null, // Fallback icon
    );

    if (isMe) {
      return Align(
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start, // Align top of bubble and avatar
          children: [
            Flexible(child: messageContent),
            if (showAvatar)
              Padding(
                padding: const EdgeInsets.only(left: 4.0, top: 4.0), // Padding between bubble and avatar
                child: avatar,
              ),
          ],
        ),
      );
    } else {
      return Align(
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start, // Align top of bubble and avatar
          children: [
            if (showAvatar)
              Padding(
                padding: const EdgeInsets.only(right: 4.0, top: 4.0), // Padding between avatar and bubble
                child: avatar,
              ),
            Flexible(child: messageContent),
          ],
        ),
      );
    }
  }
}