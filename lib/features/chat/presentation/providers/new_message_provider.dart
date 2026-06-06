import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/features/connections/data/services/connection_services.dart';
import 'package:alconnect/models/ChatModel.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:flutter/foundation.dart';

class NewMessageProvider extends ChangeNotifier {
  NewMessageProvider({
    required ConnectionServices connectionServices,
    required ChatService chatService,
  })  : _connectionServices = connectionServices,
        _chatService = chatService;

  final ConnectionServices _connectionServices;
  final ChatService _chatService;

  List<ConnectionUserModel> _connections = const [];
  String _searchQuery = '';
  bool _isLoading = false;
  String? _creatingChatUserId;

  List<ConnectionUserModel> get connections {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _connections;

    return _connections.where((connection) {
      final name = connection.name.toLowerCase();
      final headline = connection.headline.toLowerCase();
      final company = connection.company.toLowerCase();
      return name.contains(query) ||
          headline.contains(query) ||
          company.contains(query);
    }).toList();
  }

  bool get isLoading => _isLoading;
  String? get creatingChatUserId => _creatingChatUserId;
  String get searchQuery => _searchQuery;
  bool get hasSearch => _searchQuery.trim().isNotEmpty;
  bool get hasAnyConnections => _connections.isNotEmpty;
  String? _lastError;
  String? get lastError => _lastError;

  Future<void> initialize() async {
    await loadConnections();
  }

  Future<void> loadConnections() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _connectionServices.getConnections();
      final records = _extractList(response.data);

      final parsed = records
          .whereType<Map<String, dynamic>>()
          .map((record) {
            final user = record['connectedUser'] ?? record['user'];
            return user is Map<String, dynamic> ? user : record;
          })
          .whereType<Map<String, dynamic>>()
          .map(ConnectionUserModel.fromJson)
          .where((item) => item.id.trim().isNotEmpty)
          .toList();

      _connections = parsed;
    } catch (error) {
      debugPrint('Failed to load connections for new message: $error');
      _connections = const [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateSearch(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  Future<ChatModel?> createOrOpenChat(ConnectionUserModel connection) async {
    final targetUserId = connection.id.trim();
    if (targetUserId.isEmpty) return null;

    if (_creatingChatUserId == targetUserId) return null;

    _creatingChatUserId = targetUserId;
    notifyListeners();

    _lastError = null;
    try {
      final chat = await _chatService.getOrCreateChat(targetUserId);
      return chat;
    } catch (error) {
      _lastError = error.toString();
      debugPrint('Failed to create/open chat: $error');
      return null;
    } finally {
      _creatingChatUserId = null;
      notifyListeners();
    }
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;

    if (data is Map<String, dynamic>) {
      const keys = ['data', 'items', 'connections', 'users'];
      for (final key in keys) {
        final value = data[key];
        if (value is List) return value;
      }

      final nestedData = data['data'];
      if (nestedData is Map<String, dynamic>) {
        for (final key in keys) {
          final value = nestedData[key];
          if (value is List) return value;
        }
      }
    }

    return const [];
  }
}
