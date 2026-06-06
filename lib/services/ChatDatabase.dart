import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/ChatModel.dart';
import '../models/MessageModel.dart';
import 'package:alconnect/models/post/post_model.dart';

/// SQLite database service for persisting chat and message data locally.
/// Works like WhatsApp: stores all chats and messages offline for instant access.
class ChatDatabase {
  static final ChatDatabase _instance = ChatDatabase._internal();
  static Database? _database;

  factory ChatDatabase() {
    return _instance;
  }

  ChatDatabase._internal();

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'alconnect_chat.db');
    debugPrint('ChatDatabase: Initializing database at: $path');

    return openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Messages table
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        chatId TEXT NOT NULL,
        sender TEXT NOT NULL,
        receiver TEXT NOT NULL,
        content TEXT NOT NULL,
        assets TEXT DEFAULT '[]',
        seen INTEGER DEFAULT 0,
        seenAt TEXT,
        createdAt TEXT NOT NULL,
        type TEXT NOT NULL,
        currentUserId TEXT,
        syncedWithServer INTEGER DEFAULT 1,
        createdAtTimestamp INTEGER,
        FOREIGN KEY(chatId) REFERENCES chats(id)
      )
    ''');

    // Create index for faster queries
    await db.execute(
        'CREATE INDEX idx_messages_chatId ON messages(chatId)');
    await db.execute(
        'CREATE INDEX idx_messages_createdAt ON messages(createdAtTimestamp DESC)');

    // Chats table
    await db.execute('''
      CREATE TABLE chats (
        id TEXT PRIMARY KEY,
        participants TEXT NOT NULL,
        lastMessageId TEXT,
        lastMessageJson TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        unreadCount INTEGER DEFAULT 0,
        isGroup INTEGER DEFAULT 0,
        chatName TEXT,
        createdBy TEXT,
        chatType TEXT DEFAULT 'direct',
        otherUserId TEXT,
        otherUserName TEXT,
        otherUserPhoto TEXT,
        otherUserHeadline TEXT,
        participantsInfo TEXT,
        updatedAtTimestamp INTEGER,
        syncedWithServer INTEGER DEFAULT 1
      )
    ''');

    // Create index for faster queries
    await db.execute(
        'CREATE INDEX idx_chats_updatedAt ON chats(updatedAtTimestamp DESC)');

    await _createPostsTable(db);
    await _createUserTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createPostsTable(db);
      await _createUserTable(db);
    }
  }

  Future<void> _createPostsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS posts (
        id INTEGER PRIMARY KEY,
        userId TEXT NOT NULL,
        username TEXT NOT NULL,
        userPhotoUrl TEXT DEFAULT '',
        headline TEXT DEFAULT '',
        description TEXT DEFAULT '',
        postImages TEXT DEFAULT '[]',
        tags TEXT DEFAULT '[]',
        likes INTEGER DEFAULT 0,
        loves INTEGER DEFAULT 0,
        claps INTEGER DEFAULT 0,
        totalComments INTEGER DEFAULT 0,
        currentUserReaction TEXT,
        createdAt TEXT,
        createdAtTimestamp INTEGER,
        cachedAt INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_posts_createdAt ON posts(createdAtTimestamp DESC)',
    );
  }

  Future<void> _createUserTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_user (
        id TEXT PRIMARY KEY,
        json TEXT NOT NULL,
        cachedAt INTEGER NOT NULL
      )
    ''');
  }

  /// Insert or update a message in the local database
  Future<void> saveMessage(MessageModel message) async {
    final db = await database;
    final timestamp =
        _parseDateTime(message.createdAt)?.millisecondsSinceEpoch ?? 0;

    await db.insert(
      'messages',
      {
        'id': message.id,
        'chatId': message.chatId,
        'sender': message.sender,
        'receiver': message.receiver,
        'content': message.content,
        'assets': jsonEncode(message.assets),
        'seen': message.seen ? 1 : 0,
        'seenAt': message.seenAt,
        'createdAt': message.createdAt,
        'type': message.type,
        'currentUserId': message.currentUserId,
        'syncedWithServer': 1,
        'createdAtTimestamp': timestamp,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Batch insert messages for efficiency
  Future<void> saveMessages(List<MessageModel> messages) async {
    final db = await database;
    await db.transaction((txn) async {
      for (var message in messages) {
        final timestamp =
            _parseDateTime(message.createdAt)?.millisecondsSinceEpoch ?? 0;
        await txn.insert(
          'messages',
          {
            'id': message.id,
            'chatId': message.chatId,
            'sender': message.sender,
            'receiver': message.receiver,
            'content': message.content,
            'assets': jsonEncode(message.assets),
            'seen': message.seen ? 1 : 0,
            'seenAt': message.seenAt,
            'createdAt': message.createdAt,
            'type': message.type,
            'currentUserId': message.currentUserId,
            'syncedWithServer': 1,
            'createdAtTimestamp': timestamp,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Get all messages for a chat, ordered by date
  Future<List<MessageModel>> getMessagesForChat(
    String chatId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final db = await database;
    final maps = await db.query(
      'messages',
      where: 'chatId = ?',
      whereArgs: [chatId],
      orderBy: 'createdAtTimestamp DESC',
      limit: limit,
      offset: offset,
    );

    return maps
        .map((map) => _messageMapToModel(map))
        .toList()
        .reversed
        .toList(); // Reverse to get oldest first
  }

  /// Get latest messages from a chat (for preview/sync)
  Future<List<MessageModel>> getLatestMessagesForChat(
    String chatId, {
    int limit = 1,
  }) async {
    final db = await database;
    final maps = await db.query(
      'messages',
      where: 'chatId = ?',
      whereArgs: [chatId],
      orderBy: 'createdAtTimestamp DESC',
      limit: limit,
    );

    return maps.map((map) => _messageMapToModel(map)).toList();
  }

  /// Mark messages as seen in local database
  Future<void> markMessagesAsSeen(String chatId, List<String> messageIds) async {
    final db = await database;
    await db.transaction((txn) async {
      for (var messageId in messageIds) {
        await txn.update(
          'messages',
          {
            'seen': 1,
            'seenAt': DateTime.now().toIso8601String(),
          },
          where: 'id = ? AND chatId = ?',
          whereArgs: [messageId, chatId],
        );
      }
    });
  }

  /// Insert or update a chat in the local database
  Future<void> saveChat(ChatModel chat) async {
    final db = await database;
    final timestamp =
        _parseDateTime(chat.updatedAt)?.millisecondsSinceEpoch ?? 0;

    await db.insert(
      'chats',
      {
        'id': chat.id,
        'participants': jsonEncode(chat.participants),
        'lastMessageId': chat.lastMessageId,
        'lastMessageJson':
            chat.lastMessage != null ? jsonEncode(chat.lastMessage!.toJson()) : null,
        'createdAt': chat.createdAt,
        'updatedAt': chat.updatedAt,
        'unreadCount': chat.unreadCount,
        'isGroup': chat.isGroup ? 1 : 0,
        'chatName': chat.chatName,
        'createdBy': chat.createdBy,
        'chatType': chat.chatType,
        'otherUserId': chat.otherUserId,
        'otherUserName': chat.otherUserName,
        'otherUserPhoto': chat.otherUserPhoto,
        'otherUserHeadline': chat.otherUserHeadline,
        'participantsInfo':
            chat.participantsInfo != null ? jsonEncode(chat.participantsInfo) : null,
        'updatedAtTimestamp': timestamp,
        'syncedWithServer': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Batch insert chats for efficiency
  Future<void> saveChats(List<ChatModel> chats) async {
    final db = await database;
    debugPrint('ChatDatabase.saveChats: Saving ${chats.length} chats');
    
    try {
      await db.transaction((txn) async {
        for (var chat in chats) {
          final timestamp =
              _parseDateTime(chat.updatedAt)?.millisecondsSinceEpoch ?? 0;
          await txn.insert(
            'chats',
            {
              'id': chat.id,
              'participants': jsonEncode(chat.participants),
              'lastMessageId': chat.lastMessageId,
              'lastMessageJson': chat.lastMessage != null
                  ? jsonEncode(chat.lastMessage!.toJson())
                  : null,
              'createdAt': chat.createdAt,
              'updatedAt': chat.updatedAt,
              'unreadCount': chat.unreadCount,
              'isGroup': chat.isGroup ? 1 : 0,
              'chatName': chat.chatName,
              'createdBy': chat.createdBy,
              'chatType': chat.chatType,
              'otherUserId': chat.otherUserId,
              'otherUserName': chat.otherUserName,
              'otherUserPhoto': chat.otherUserPhoto,
              'otherUserHeadline': chat.otherUserHeadline,
              'participantsInfo': chat.participantsInfo != null
                  ? jsonEncode(chat.participantsInfo)
                  : null,
              'updatedAtTimestamp': timestamp,
              'syncedWithServer': 1,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
      debugPrint('ChatDatabase.saveChats: Successfully saved ${chats.length} chats to DB');
    } catch (e) {
      debugPrint('ChatDatabase.saveChats ERROR: Failed to save chats: $e');
      rethrow;
    }
  }

  /// Get all chats, ordered by most recent activity
  Future<List<ChatModel>> getAllChats(String currentUserId) async {
    final db = await database;
    debugPrint('ChatDatabase.getAllChats: Fetching all chats for user: $currentUserId');
    
    try {
      final maps = await db.query(
        'chats',
        orderBy: 'updatedAtTimestamp DESC',
      );
      debugPrint('ChatDatabase.getAllChats: Found ${maps.length} chats in DB');
      
      final result = maps.map((map) => _chatMapToModel(map, currentUserId)).toList();
      return result;
    } catch (e) {
      debugPrint('ChatDatabase.getAllChats ERROR: $e');
      rethrow;
    }
  }

  /// Get a single chat by ID
  Future<ChatModel?> getChatById(String chatId, String currentUserId) async {
    final db = await database;
    final maps = await db.query(
      'chats',
      where: 'id = ?',
      whereArgs: [chatId],
    );

    if (maps.isEmpty) return null;
    return _chatMapToModel(maps.first, currentUserId);
  }

  /// Update unread count for a chat
  Future<void> updateChatUnreadCount(String chatId, int unreadCount) async {
    final db = await database;
    await db.update(
      'chats',
      {
        'unreadCount': unreadCount,
        'updatedAtTimestamp': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [chatId],
    );
  }

  /// Update last message for a chat
  Future<void> updateChatLastMessage(
      String chatId, MessageModel? message) async {
    final db = await database;
    await db.update(
      'chats',
      {
        'lastMessageId': message?.id,
        'lastMessageJson':
            message != null ? jsonEncode(message.toJson()) : null,
        'updatedAtTimestamp': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [chatId],
    );
  }

  /// Delete a message from local database
  Future<void> deleteMessage(String messageId) async {
    final db = await database;
    await db.delete(
      'messages',
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }

  /// Delete all messages from a chat (optional cleanup)
  Future<void> deleteMessagesForChat(String chatId) async {
    final db = await database;
    await db.delete(
      'messages',
      where: 'chatId = ?',
      whereArgs: [chatId],
    );
  }

  /// Delete a chat from local database
  Future<void> deleteChat(String chatId) async {
    final db = await database;
    await db.delete(
      'chats',
      where: 'id = ?',
      whereArgs: [chatId],
    );
  }

  /// Clear all local data (for logout)
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('messages');
      await txn.delete('chats');
      await txn.delete('posts');
      await txn.delete('cached_user');
    });
  }

  // ─── POSTS ───────────────────────────────────────────────

  /// Save/replace a batch of posts (page 1 only — clears old first).
  Future<void> savePostsPage1(List<PostModel> posts) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('posts');
      for (final post in posts) {
        await txn.insert(
          'posts',
          _postToMap(post),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Append posts from page 2+ (do not clear first).
  Future<void> appendPosts(List<PostModel> posts) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final post in posts) {
        await txn.insert(
          'posts',
          _postToMap(post),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Get cached posts ordered by newest first.
  Future<List<PostModel>> getCachedPosts({int limit = 30}) async {
    final db = await database;
    final maps = await db.query(
      'posts',
      orderBy: 'createdAtTimestamp DESC',
      limit: limit,
    );
    return maps.map(_postFromMap).toList();
  }

  /// Upsert a single post (for reaction/comment count updates).
  Future<void> upsertPost(PostModel post) async {
    final db = await database;
    await db.insert(
      'posts',
      _postToMap(post),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Delete all cached posts (on logout).
  Future<void> clearPosts() async {
    final db = await database;
    await db.delete('posts');
  }

  Map<String, dynamic> _postToMap(PostModel post) {
    final ts = post.createdAt?.millisecondsSinceEpoch ?? 0;
    return {
      'id': post.id,
      'userId': post.userId,
      'username': post.username,
      'userPhotoUrl': post.userPhotoUrl,
      'headline': post.headline,
      'description': post.description,
      'postImages': jsonEncode(post.postImages),
      'tags': jsonEncode(post.tags),
      'likes': post.likes,
      'loves': post.loves,
      'claps': post.claps,
      'totalComments': post.totalComments,
      'currentUserReaction': post.currentUserReaction,
      'createdAt': post.createdAt?.toIso8601String(),
      'createdAtTimestamp': ts,
      'cachedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  PostModel _postFromMap(Map<String, dynamic> map) {
    List<String> decodeList(String? raw) {
      if (raw == null) return [];
      try {
        return List<String>.from(jsonDecode(raw) as List);
      } catch (_) {
        return [];
      }
    }

    return PostModel(
      id: map['id'] as int,
      userId: map['userId'] as String,
      username: map['username'] as String,
      userPhotoUrl: map['userPhotoUrl'] as String? ?? '',
      headline: map['headline'] as String? ?? '',
      description: map['description'] as String? ?? '',
      postImages: decodeList(map['postImages'] as String?),
      tags: decodeList(map['tags'] as String?),
      likes: map['likes'] as int? ?? 0,
      loves: map['loves'] as int? ?? 0,
      claps: map['claps'] as int? ?? 0,
      totalComments: map['totalComments'] as int? ?? 0,
      currentUserReaction: map['currentUserReaction'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }

  // ─── USER PROFILE ─────────────────────────────────────────

  /// Save logged-in user profile JSON.
  Future<void> saveUser(Map<String, dynamic> userJson, String userId) async {
    final db = await database;
    await db.insert(
      'cached_user',
      {
        'id': userId,
        'json': jsonEncode(userJson),
        'cachedAt': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Load cached user profile JSON. Returns null if never cached.
  Future<Map<String, dynamic>?> loadUser() async {
    final db = await database;
    final maps = await db.query('cached_user', limit: 1);
    if (maps.isEmpty) return null;
    try {
      return jsonDecode(maps.first['json'] as String) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Delete user profile (on logout).
  Future<void> clearUser() async {
    final db = await database;
    await db.delete('cached_user');
  }

  /// Helper: Convert DateTime or String to DateTime
  DateTime? _parseDateTime(dynamic date) {
    if (date is DateTime) return date;
    if (date is String && date.isNotEmpty) {
      try {
        return DateTime.parse(date);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Helper: Convert database map to MessageModel
  MessageModel _messageMapToModel(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as String,
      chatId: map['chatId'] as String,
      sender: map['sender'] as String,
      receiver: map['receiver'] as String,
      content: map['content'] as String,
      assets: jsonDecode(map['assets'] as String? ?? '[]') as List<dynamic>,
      seen: (map['seen'] as int) == 1,
      seenAt: map['seenAt'],
      createdAt: map['createdAt'],
      type: map['type'] as String,
      currentUserId: map['currentUserId'],
    );
  }

  /// Helper: Convert database map to ChatModel
  ChatModel _chatMapToModel(Map<String, dynamic> map, String currentUserId) {
    MessageModel? lastMessage;
    if (map['lastMessageJson'] != null) {
      try {
        final json = jsonDecode(map['lastMessageJson'] as String);
        lastMessage = MessageModel.fromJson(
            {...json, 'currentUserId': currentUserId});
      } catch (_) {
        // Silently ignore JSON decode errors
      }
    }

    List<String> participants = [];
    try {
      participants =
          List<String>.from(jsonDecode(map['participants'] as String? ?? '[]'));
    } catch (_) {
      // Silently ignore
    }

    List<Map<String, dynamic>>? participantsInfo;
    if (map['participantsInfo'] != null) {
      try {
        participantsInfo = List<Map<String, dynamic>>.from(
            jsonDecode(map['participantsInfo'] as String));
      } catch (_) {
        // Silently ignore
      }
    }

    return ChatModel(
      id: map['id'] as String,
      participants: participants,
      lastMessageId: map['lastMessageId'],
      lastMessage: lastMessage,
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      unreadCount: (map['unreadCount'] as int?) ?? 0,
      isGroup: (map['isGroup'] as int) == 1,
      chatName: map['chatName'],
      createdBy: map['createdBy'],
      chatType: map['chatType'] ?? 'direct',
      otherUserId: map['otherUserId'],
      otherUserName: map['otherUserName'],
      otherUserPhoto: map['otherUserPhoto'],
      otherUserHeadline: map['otherUserHeadline'],
      participantsInfo: participantsInfo,
    );
  }
}
