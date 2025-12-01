import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/network_exceptions.dart';
import '../../core/storage/token_storage.dart';
import '../../presentation/providers/locale_provider.dart';

final dioProvider = Provider<DioClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final locale = ref.watch(localeProvider);
  return DioClient(
    tokenProvider: tokenStorage.getToken,
    localeProvider: () => locale.languageCode,
  );
});

class AuthRepository {
  AuthRepository(this._ref);

  final Ref _ref;

  DioClient get _dioClient => _ref.read(dioProvider);

  Future<ApiResult<_AuthPayload>> login(String username, String password) async {
    try {
      final res = await _dioClient.client.post(
        '/api/auth/login',
        data: {'username': username, 'password': password},
      );
      final data = res.data as Map<String, dynamic>;
      return ApiSuccess(
        _AuthPayload(
          token: data['token'] as String,
          username: data['username'] as String? ?? '',
          roles: List<String>.from(data['roles'] ?? []),
        ),
      );
    } catch (e) {
      return ApiFailure(_mapError(e));
    }
  }

  Future<_Session?> getSession() async {
    try {
      final res = await _dioClient.client.get('/api/auth/me');
      final data = res.data as Map<String, dynamic>;
      return _Session(
        username: data['username'] as String? ?? '',
        roles: List<String>.from(data['roles'] ?? []),
      );
    } catch (_) {
      return null;
    }
  }

  String _mapError(Object e) {
    if (e is NetworkException) return e.message;
    return 'Network error';
  }
}

class _AuthPayload {
  _AuthPayload({required this.token, required this.username, required this.roles});
  final String token;
  final String username;
  final List<String> roles;
}

class _Session {
  _Session({required this.username, required this.roles});
  final String username;
  final List<String> roles;
}
