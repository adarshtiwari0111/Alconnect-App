import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/models/ChatModel.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/features/chat/presentation/providers/inbox_provider.dart';
import 'package:alconnect/features/chat/presentation/widgets/online_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/services/SocketService.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';

/// Inbox screen showing all and unread conversations.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    InboxProvider? existingProvider;
    try {
      existingProvider = Provider.of<InboxProvider>(context, listen: false);
    } catch (_) {
      existingProvider = null;
    }

    if (existingProvider != null) {
      return Consumer<InboxProvider>(
        builder: (context, provider, _) => _InboxScaffold(
          tabController: _tabController,
          provider: provider,
        ),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => InboxProvider(
        chatService: Get.find<ChatService>(),
        socketService: Get.find<SocketService>(),
        tokenService: Get.find<ITokenService>(),
      )..initialize(),
      child: Consumer<InboxProvider>(
        builder: (context, provider, _) => _InboxScaffold(
          tabController: _tabController,
          provider: provider,
        ),
      ),
    );
  }
}

class _InboxScaffold extends StatelessWidget {
  const _InboxScaffold({
    required this.tabController,
    required this.provider,
  });

  final TabController tabController;
  final InboxProvider provider;

  @override
  Widget build(BuildContext context) {
    final unreadChats = provider.unreadChats;

    return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          title: Text(
            "Messages",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: AppColors.textPrimary,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add, color: AppColors.primary),
              onPressed: () async {
                final result = await Get.toNamed(AppRoutes.newMessage);

                if (result != null) {
                  await provider.loadChats();
                  if (result is ChatModel) {
                    Get.toNamed(
                      AppRoutes.chat,
                      arguments: {'chat': result},
                    );
                  }
                }
              },
            )
          ],
          bottom: TabBar(
            controller: tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.grey,
            tabs: [
              const Tab(text: "All"),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Unread"),
                    if (unreadChats.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          unreadChats.length.toString(),
                          style: TextStyle(
                              color: AppColors.surface, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: tabController,
          children: [
            provider.isLoading
                ? FeedSkeletons.listTiles()
                : provider.allChats.isEmpty
                    ? const Center(child: Text("No conversations yet"))
                    : ChatList(
                        chats: provider.allChats,
                        onRefresh: provider.loadChats,
                        onChatOpened: provider.markChatOpened,
                        inboxProvider: provider,
                      ),
            provider.isLoading
                ? FeedSkeletons.listTiles()
                : unreadChats.isEmpty
                    ? const Center(child: Text("No unread messages"))
                    : ChatList(
                        chats: unreadChats,
                        onRefresh: provider.loadChats,
                        onChatOpened: provider.markChatOpened,
                        inboxProvider: provider,
                      ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final result = await Get.toNamed(AppRoutes.newMessage);

            if (result != null) {
              await provider.loadChats();
              if (result is ChatModel) {
                Get.toNamed(
                  AppRoutes.chat,
                  arguments: {'chat': result},
                );
              }
            }
          },
          backgroundColor: AppColors.primary,
          child: const Icon(
            Iconsax.message_add_14,
            color: AppColors.white,
          ),
        ),
    );
  }
}

class ChatList extends StatelessWidget {
  final List<ChatModel> chats;
  final Function onRefresh;
  final ValueChanged<ChatModel> onChatOpened;
  final InboxProvider? inboxProvider;

  const ChatList({
    Key? key,
    required this.chats,
    required this.onRefresh,
    required this.onChatOpened,
    this.inboxProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await onRefresh();
      },
      child: ListView.builder(
        itemCount: chats.length,
        itemBuilder: (context, index) {
          final chat = chats[index];

          final String formattedTime = _formatChatTime(chat);
          final String lastMessagePreview = _messagePreview(chat);

          return GestureDetector(
            onTap: () async {
              onChatOpened(chat);
              await Get.toNamed(
                AppRoutes.chat,
                arguments: {'chat': chat},
              );
              onRefresh();
            },
            child: ListTile(
              key: ValueKey(chat.id),
              // Explicit SizedBox gives ListTile a well-defined leading size
              // so it never has to compute intrinsic height through the Stack.
              leading: SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: _validPhoto(chat.otherUserPhoto)
                          ? cachedNetworkImageProvider(chat.otherUserPhoto)
                          : const AssetImage("assets/images/profile_1.jpeg")
                              as ImageProvider,
                    ),
                    if (inboxProvider != null)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: OnlineStatusIndicator(
                          isOnline: inboxProvider!
                              .isUserOnline(chat.otherUserId ?? ''),
                          size: 14,
                          padding: const EdgeInsets.all(1),
                        ),
                      ),
                  ],
                ),
              ),
              title: Text(
                chat.otherUserName ?? 'Unknown User',
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              // Use a plain Text for subtitle — Row with Flexible can fail when
              // ListTile passes unconstrained width during intrinsic measurement.
              subtitle: Text(
                lastMessagePreview,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: chat.unreadCount > 0 ? AppColors.black : AppColors.grey,
                ),
              ),
              // mainAxisSize.min is essential: without it Column asks for
              // double.infinity height in ListTile's unconstrained trailing
              // measurement pass, which breaks the sliver layout assertion.
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formattedTime,
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                  if (chat.unreadCount > 0) ...[
                    const SizedBox(height: 4),
                    // No alignment or BoxConstraints — those cause the Container
                    // to expand to the full tile width in Column's loose pass.
                    // Badge size comes purely from padding + text content.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        child: Text(
                          chat.unreadCount > 99
                              ? '99+'
                              : chat.unreadCount.toString(),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

String _messagePreview(ChatModel chat) {
  final fromLastMessage = chat.lastMessage?.content.trim() ?? '';
  if (fromLastMessage.isNotEmpty) {
    return fromLastMessage;
  }

  final legacy = chat.currentMessage?.trim() ?? '';
  if (legacy.isNotEmpty) {
    return legacy;
  }

  return 'No messages yet';
}

String _formatChatTime(ChatModel chat) {
  final dynamic sourceTime =
      chat.lastMessage?.createdAt ?? chat.updatedAt ?? chat.createdAt;

  DateTime? dateTime;
  if (sourceTime is DateTime) {
    dateTime = sourceTime;
  } else if (sourceTime is String && sourceTime.trim().isNotEmpty) {
    dateTime = DateTime.tryParse(sourceTime);
  }

  if (dateTime == null) return '';

  final now = DateTime.now();
  if (dateTime.year == now.year &&
      dateTime.month == now.month &&
      dateTime.day == now.day) {
    return DateFormat('HH:mm').format(dateTime);
  }

  final yesterday = now.subtract(const Duration(days: 1));
  if (dateTime.year == yesterday.year &&
      dateTime.month == yesterday.month &&
      dateTime.day == yesterday.day) {
    return 'Yesterday';
  }

  return DateFormat('MMM d').format(dateTime);
}

bool _validPhoto(String? value) {
  if (value == null) return false;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;

  final lower = trimmed.toLowerCase();
  if (lower == 'nill' || lower == 'null' || lower.startsWith('file://')) {
    return false;
  }

  return lower.startsWith('http://') || lower.startsWith('https://');
}



