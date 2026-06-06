import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/features/chat/presentation/providers/chat_screen_provider.dart';
import 'package:alconnect/features/chat/presentation/widgets/typing_indicator.dart';
import 'package:alconnect/services/SocketService.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'package:alconnect/models/ChatModel.dart';
import 'package:alconnect/features/chat/presentation/widgets/business_interest_reply_bubble.dart';
import 'package:alconnect/widgets/TOwnMessageCard.dart';
import 'package:alconnect/widgets/TReplyCard.dart';
import 'package:alconnect/services/open_chat_state.dart';

/// Real-time conversation screen with socket events and message composer.
class ChatScreen extends StatefulWidget {
  final ChatModel chat;
  final String? initialMessage;

  const ChatScreen({
    Key? key,
    required this.chat,
    this.initialMessage,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  @override
  void initState() {
    super.initState();
    // Set open chatId when chat screen is opened
    OpenChatState.instance.setOpenChatId(widget.chat.id);
  }

  @override
  void dispose() {
    // Clear open chatId when chat screen is closed
    OpenChatState.instance.setOpenChatId(null);
    super.dispose();
  }

  /* ================= UI ================= */

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatScreenProvider(
        chatService: Get.find<ChatService>(),
        socketService: Get.find<SocketService>(),
        tokenService: Get.find<ITokenService>(),
        chat: widget.chat,
        initialMessage: widget.initialMessage,
      )..initialize(),
      child: Consumer<ChatScreenProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              title: Text(widget.chat.otherUserName ?? "Chat"),
            ),
            body: Column(
              children: [
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          controller: provider.scrollController,
                          padding: const EdgeInsets.all(8),
                          itemCount: provider.messages.length,
                          itemBuilder: (context, index) {
                            final message = provider.messages[index];
                            final isMe = message.sender == provider.currentUserId;

                            final time = message.formattedTime;
                            final interestReply = message.businessInterestReply;

                            if (interestReply != null) {
                              return KeyedSubtree(
                                key: ValueKey(message.id),
                                child: BusinessInterestReplyBubble(
                                  payload: interestReply,
                                  time: time,
                                  isMe: isMe,
                                  isSeen: message.seen,
                                  viewerUserId: provider.currentUserId,
                                  otherUserName: widget.chat.otherUserName,
                                ),
                              );
                            }

                            if (isMe) {
                              return KeyedSubtree(
                                key: ValueKey(message.id),
                                child: OwnMessageCard(
                                  message.displayContent,
                                  time,
                                  isSeen: message.seen,
                                ),
                              );
                            } else {
                              return KeyedSubtree(
                                key: ValueKey(message.id),
                                child: ReplyCard(message.displayContent, time),
                              );
                            }
                          },
                        ),
                ),
                if (provider.isTyping)
                  TypingIndicator(
                    userName: widget.chat.otherUserName ?? 'User',
                  ),
                _buildInput(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInput(ChatScreenProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: provider.messageController,
                  focusNode: provider.focusNode,
                  onChanged: provider.handleTyping,
                  maxLines: 4,
                  minLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: provider.isSending
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: provider.isSending ? null : provider.sendMessage,
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
