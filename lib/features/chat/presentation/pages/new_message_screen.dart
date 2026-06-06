import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:provider/provider.dart';

import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/features/chat/presentation/providers/new_message_provider.dart';
import 'package:alconnect/features/connections/data/services/connection_services.dart';
import 'package:alconnect/models/connection/connection_models.dart';

/// Contact picker/search UI for starting a new message thread.
class NewMessageScreen extends StatefulWidget {
  const NewMessageScreen({super.key});

  @override
  State<NewMessageScreen> createState() => _NewMessageScreenState();
}

class _NewMessageScreenState extends State<NewMessageScreen> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NewMessageProvider(
        connectionServices: Get.find<ConnectionServices>(),
        chatService: Get.find<ChatService>(),
      )..initialize(),
      child: Consumer<NewMessageProvider>(
        builder: (context, provider, _) {
          final contacts = provider.connections;

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_outlined),
                onPressed: () => Navigator.pop(context),
              ),
              backgroundColor: AppColors.surface,
              scrolledUnderElevation: 0,
              title: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextFormField(
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  onChanged: provider.updateSearch,
                  decoration: InputDecoration(
                    hintText: 'Search connections',
                    hintStyle: AppTextStyles.style(),
                    border: InputBorder.none,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  style: AppTextStyles.style(),
                ),
              ),
            ),
            backgroundColor: AppColors.surface,
            body: _buildBody(context, provider, contacts),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NewMessageProvider provider,
    List<ConnectionUserModel> contacts,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (contacts.isEmpty) {
      if (provider.hasSearch && provider.hasAnyConnections) {
        return const Center(
          child: Text('No results for your search'),
        );
      }

      return const Center(
        child: Text('No connections yet. Connect with alumni to start chatting.'),
      );
    }

    final grouped = _buildGroupedContacts(contacts);

    return RefreshIndicator(
      onRefresh: provider.loadConnections,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: grouped.length,
        itemBuilder: (context, index) {
          final item = grouped[index];

          if (item.isHeader) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.surfaceMuted,
              child: Text(
                item.header!,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }

          final contact = item.contact!;
          final isBusy = provider.creatingChatUserId == contact.id;

          return Column(
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.surfaceMuted,
                  backgroundImage: _validPhoto(contact.photoUrl)
                      ? cachedNetworkImageProvider(contact.photoUrl)
                      : const AssetImage('assets/images/profile_1.jpeg')
                          as ImageProvider,
                ),
                title: Text(
                  contact.name.isEmpty ? 'Unknown User' : contact.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  contact.headline.isNotEmpty
                      ? contact.headline
                      : (contact.company.isNotEmpty
                          ? contact.company
                          : 'Connection'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                onTap: isBusy
                    ? null
                    : () async {
                        final chat = await provider.createOrOpenChat(contact);
                        if (!mounted) return;

                        if (chat == null) {
                          final err = provider.lastError ?? 'Unknown error';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Chat error: $err'),
                              duration: const Duration(seconds: 8),
                            ),
                          );
                          return;
                        }

                        // Return the new chat to inbox, let it handle reload + navigation
                        Get.back(result: chat);
                      },
              ),
              const Divider(height: 1),
            ],
          );
        },
      ),
    );
  }

  List<_ListItem> _buildGroupedContacts(List<ConnectionUserModel> contacts) {
    final sorted = [...contacts]
      ..sort((a, b) => _displayName(a).toLowerCase().compareTo(
            _displayName(b).toLowerCase(),
          ));

    final grouped = <_ListItem>[];
    String? currentHeader;

    for (final contact in sorted) {
      final name = _displayName(contact);
      final initial = name.isEmpty
          ? '#'
          : name.characters.first.toUpperCase();
      final header = RegExp(r'[A-Z]').hasMatch(initial) ? initial : '#';

      if (header != currentHeader) {
        grouped.add(_ListItem.header(header));
        currentHeader = header;
      }

      grouped.add(_ListItem.contact(contact));
    }

    return grouped;
  }

  String _displayName(ConnectionUserModel contact) {
    final trimmed = contact.name.trim();
    return trimmed.isEmpty ? 'Unknown User' : trimmed;
  }

  bool _validPhoto(String value) {
    final trimmed = value.trim().toLowerCase();
    if (trimmed.isEmpty || trimmed == 'nill' || trimmed == 'null') {
      return false;
    }
    return value.startsWith('http://') || value.startsWith('https://');
  }
}

class _ListItem {
  final String? header;
  final ConnectionUserModel? contact;

  const _ListItem._({this.header, this.contact});

  const _ListItem.header(String value) : this._(header: value);

  const _ListItem.contact(ConnectionUserModel value) : this._(contact: value);

  bool get isHeader => header != null;
}

