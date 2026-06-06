import 'dart:convert';

/// Parsed payload for chat messages that reply to a business interest.
class BusinessInterestReplyPayload {
  const BusinessInterestReplyPayload({
    required this.text,
    required this.businessId,
    required this.businessName,
    required this.interestType,
    required this.interestMessage,
    required this.fromUserId,
    required this.fromUserName,
    this.interestId,
    this.fromUserPhotoUrl = '',
  });

  final String text;
  final int? interestId;
  final int businessId;
  final String businessName;
  final String interestType;
  final String interestMessage;
  final String fromUserId;
  final String fromUserName;
  final String fromUserPhotoUrl;

  static const typeKey = 'business_interest_reply';

  bool get hasReplyText => text.trim().isNotEmpty;

  /// Encode for API [content] field.
  static String encode({
    required String text,
    required Map<String, dynamic> quote,
  }) {
    return jsonEncode({
      '__alconnectType': typeKey,
      'text': text,
      'quote': quote,
    });
  }

  static BusinessInterestReplyPayload? tryParse(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith('{')) return null;
    try {
      final map = jsonDecode(trimmed);
      if (map is! Map) return null;
      if (map['__alconnectType'] != typeKey) return null;
      final quote = map['quote'];
      if (quote is! Map) return null;

      return BusinessInterestReplyPayload(
        text: (map['text'] ?? '').toString(),
        interestId: _asInt(quote['interestId']),
        businessId: _asInt(quote['businessId']) ?? 0,
        businessName: (quote['businessName'] ?? '').toString(),
        interestType: (quote['interestType'] ?? '').toString(),
        interestMessage: (quote['interestMessage'] ?? '').toString(),
        fromUserId: (quote['fromUserId'] ?? '').toString(),
        fromUserName: (quote['fromUserName'] ?? '').toString(),
        fromUserPhotoUrl: (quote['fromUserPhotoUrl'] ?? '').toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
