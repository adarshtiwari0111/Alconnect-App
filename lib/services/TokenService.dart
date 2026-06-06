import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';

/// Secure token storage and JWT helper utilities.
class TokenService implements ITokenService {
  TokenService._internal({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static final TokenService _instance = TokenService._internal();
  factory TokenService({FlutterSecureStorage? storage}) {
    if (storage != null) {
      return TokenService._internal(storage: storage);
    }
    return _instance;
  }

  final FlutterSecureStorage _storage;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  /* ---------------------------------------------------------
     Save Tokens
  ---------------------------------------------------------- */

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  /* ---------------------------------------------------------
     Get Tokens
  ---------------------------------------------------------- */

  @override
  Future<String?> getAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  @override
  Future<String?> getRefreshToken() async {
    return _storage.read(key: _refreshTokenKey);
  }

  /* ---------------------------------------------------------
     Decode JWT Payload Safely
  ---------------------------------------------------------- */

  Future<Map<String, dynamic>?> _decodeAccessToken() async {
    final token = await getAccessToken();
    if (token == null) return null;

    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));

      return json.decode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /* ---------------------------------------------------------
     Extract User ID
  ---------------------------------------------------------- */

  @override
  Future<String?> getUserId() async {
    final payload = await _decodeAccessToken();
    // JWT uses 'sub' as the user ID field (standard); 'userId' is a legacy fallback
    return (payload?['userId'] ?? payload?['sub'])?.toString();
  }

  /* ---------------------------------------------------------
     Check Token Expiration
  ---------------------------------------------------------- */

  @override
  Future<bool> isAccessTokenExpired() async {
    final payload = await _decodeAccessToken();
    if (payload == null || payload['exp'] == null) return true;

    final expiry = DateTime.fromMillisecondsSinceEpoch(payload['exp'] * 1000);

    return DateTime.now().isAfter(expiry);
  }

  /* ---------------------------------------------------------
     Login State
  ---------------------------------------------------------- */

  @override
  Future<bool> isLoggedIn() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    return true;
  }

  /* ---------------------------------------------------------
     Clear Tokens
  ---------------------------------------------------------- */

  @override
  Future<void> clearTokens() async {
    await _storage.deleteAll();
  }
}
