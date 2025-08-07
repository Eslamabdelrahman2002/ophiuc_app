import 'package:flutter/material.dart';
import 'package:graduation_project/Core/utils/assets_images.dart'; // Ensure this path is correct
import 'package:graduation_project/Feuatures/chat/presentation/view/widget/chat_bubble.dart';
import 'package:graduation_project/Feuatures/chat/presentation/view/widget/input_text.dart';
import '../../data/gemini_service.dart';

class ChatBody extends StatefulWidget {
  final String? userName;
  const ChatBody({super.key, this.userName});

  @override
  State<ChatBody> createState() => _ChatBodyState();
}

class _ChatBodyState extends State<ChatBody> {
  final TextEditingController _messageController = TextEditingController();
  final GeminiService _geminiService = GeminiService();
  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    // Removed initial chatbot text messages as requested.
    // The chat will start visually with just the robot image (if no messages)
    // or when the user types the first message.
  }

  void _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add({'text': message, 'isMe': true, 'timestamp': _getCurrentTimestamp(), 'showAvatar': true});
    });
    _messageController.clear();

    try {
      final reply = await _geminiService.sendMessage(message);
      setState(() {
        _messages.add({'text': reply, 'isMe': false, 'timestamp': _getCurrentTimestamp(), 'showAvatar': true});
      });
    } catch (e) {
      setState(() {
        _messages.add({'text': 'Error: ${e.toString()}', 'isMe': false, 'timestamp': _getCurrentTimestamp(), 'showAvatar': true});
      });
    }
  }

  String _getCurrentTimestamp() {
    final now = DateTime.now();
    return "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(Assets.background), fit: BoxFit.cover)), // Keep if background image is desired
      child: SafeArea(
        child: Column(
          children: [

            Expanded(
              child: _messages.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 80, // Adjust size as needed
                      backgroundImage: AssetImage('assets/images/bot_avatar.png'), // The robot image
                      backgroundColor: Colors.transparent, // Ensure no background color if image fills circle
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Hello! 😊',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'How can I help?',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _messages.length,
                itemBuilder: (_, index) {
                  final msg = _messages[index];
                  String? avatarAsset;
                  if (msg['isMe']) {
                    avatarAsset = 'assets/images/User-avatar.png'; // Replace with actual user avatar asset
                  } else {
                    avatarAsset = 'assets/images/bot_avatar1.png'; // Replace with actual bot avatar asset
                  }

                  return ChatBubble(
                    message: msg['text'],
                    isMe: msg['isMe'],
                    timestamp: msg['timestamp'],
                    showAvatar: msg['showAvatar'],
                    avatarAsset: avatarAsset,
                  );
                },
              ),
            ),
            InputText(
              controller: _messageController,
              onSendPressed: _sendMessage,
              onCameraPressed: () {
                print('Camera button pressed');
              },
              onMicPressed: () {
                print('Microphone button pressed');
              },
            ),
          ],
        ),
      ),
    );
  }
}