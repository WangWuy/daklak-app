import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  throw UnimplementedError('TokenStorage not initialized');
});

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;
  static const _tokenKey = 'auth_token';

  Future<void> init() async {
    // Nothing to preload yet; placeholder for future migrations.
  }

  Future<void> setToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _storage.delete(key: _tokenKey);
    } else {
      await _storage.write(key: _tokenKey, value: token);
    }
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);
}
