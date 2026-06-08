import 'package:flutter/material.dart';
import 'package:alconnect/app/theme/app_colors.dart';

// DEPRECATED: Static UI prototype. Use ChatScreen instead.
// This file is kept only for reference. Do NOT use in navigation.
class ChatConversationScreen extends StatelessWidget {
  const ChatConversationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      body: const SafeArea(
        child: Column(
          children: [
            ChatHeader(),
            Expanded(child: ChatMessages()),
            ChatInputField(),
          ],
        ),
      ),
    );
  }
}

class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: base,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          const SizedBox(width: 10),
          const CircleAvatar(
            backgroundImage: AssetImage("assets/images/profile_women.png"),
            radius: 20,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Larry Machigo",
                  style: TextStyle(
                      color: AppColors.white, fontWeight: FontWeight.bold)),
              Text("Online",
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.call, color: AppColors.white),
          const SizedBox(width: 16),
          const Icon(Icons.video_call, color: AppColors.white),
        ],
      ),
    );
  }
}

class ChatMessages extends StatelessWidget {
  const ChatMessages({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ChatBubble(text: "Hey ðŸ‘‹", isMe: false),
        ChatBubble(text: "Are you available for a New UI Project", isMe: false),
        ChatBubble(text: "Hello!", isMe: true),
        ChatBubble(text: "yes, have some space for the new task", isMe: true),
        ChatBubble(text: "Cool, should I share the details now?", isMe: false),
        ChatBubble(text: "Yes Sure, please", isMe: true),
        ChatBubble(text: "Great, here is the SOW of the Project", isMe: false),
        FileBubble(filename: "UI Brief.docx", size: "250.98 KB"),
        ChatBubble(text: "Ok. Let me check", isMe: true),
      ],
    );
  }
}

class ChatBubble extends StatelessWidget {
  final String text;
  final bool isMe;

  const ChatBubble({super.key, required this.text, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? AppColors.surface : scheme.primaryContainer,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 20 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 20),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? AppColors.textPrimary : scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class FileBubble extends StatelessWidget {
  final String filename;
  final String size;

  const FileBubble({super.key, required this.filename, required this.size});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_drive_file, color: scheme.onPrimaryContainer),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(filename,
                    style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold)),
                Text(size,
                    style:
                    TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
            const SizedBox(width: 10),
            Icon(Icons.download, color: scheme.onPrimaryContainer),
          ],
        ),
      ),
    );
  }
}

class ChatInputField extends StatelessWidget {
  const ChatInputField({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(12),
      color: base,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: "Ok. Let me check",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(Icons.send, color: base),
            ),
          ),
        ],
      ),
    );
  }
}


