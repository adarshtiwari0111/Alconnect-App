import 'package:flutter/material.dart';

import 'package:alconnect/features/chat/presentation/providers/inbox_provider.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/services/SocketService.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';

class InboxProviderWrapper extends StatelessWidget {
  final Widget child;
  const InboxProviderWrapper({required this.child, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<InboxProvider>(
      create: (_) => InboxProvider(
        chatService: Get.find<ChatService>(),
        socketService: Get.find<SocketService>(),
        tokenService: Get.find<ITokenService>(),
      )..initialize(),
      child: child,
    );
  }
}
