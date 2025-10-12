import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  static final TokenStorageService _instance = TokenStorageService._internal();
  factory TokenStorageService() => _instance;
  TokenStorageService._internal();

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Token storage keys
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _expiredTimeKey = 'token_expired_time';

  /// Save authentication tokens
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    int? expiresIn,
  }) async {
    await _secureStorage.write(key: _accessTokenKey, value: accessToken);

    if (refreshToken != null) {
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    }

    if (expiresIn != null) {
      final expiredTime = DateTime.now().add(
        Duration(seconds: expiresIn - 240), // 4 minutes buffer
      );
      await _secureStorage.write(
        key: _expiredTimeKey,
        value: expiredTime.toIso8601String(),
      );
    }
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  /// Clear all tokens
  Future<void> clearTokens() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _secureStorage.delete(key: _expiredTimeKey);
  }

  /// Check if token is valid
  Future<bool> hasValidToken() async {
    final accessToken = await _secureStorage.read(key: _accessTokenKey);
    final expiredTimeStr = await _secureStorage.read(key: _expiredTimeKey);

    if (accessToken == null || expiredTimeStr == null) return false;

    try {
      final expiredTime = DateTime.parse(expiredTimeStr);
      return DateTime.now().isBefore(expiredTime);
    } catch (e) {
      return false;
    }
  }
}
