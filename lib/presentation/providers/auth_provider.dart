import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/storage/token_storage.dart';
import '../../data/repositories/auth_repository.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = AuthRepository(ref);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthNotifier(repo, tokenStorage);
});

sealed class AuthState {
  const AuthState();
}

class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class Authenticated extends AuthState {
  const Authenticated(this.username, this.roles);
  final String username;
  final List<String> roles;
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo, this._storage) : super(const AuthUnknown()) {
    _bootstrap();
  }

  final AuthRepository _repo;
  final TokenStorage _storage;

  Future<void> _bootstrap() async {
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) {
      state = const Unauthenticated();
      return;
    }
    final me = await _repo.getSession();
    if (me != null) {
      state = Authenticated(me.username, me.roles);
    } else {
      state = const Unauthenticated();
    }
  }

  Future<ApiResult<void>> login(String username, String password) async {
    final res = await _repo.login(username, password);
    switch (res) {
      case ApiSuccess(:final data):
        await _storage.setToken(data.token);
        state = Authenticated(data.username, data.roles);
        return const ApiSuccess(null);
      case ApiFailure(:final message):
        state = const Unauthenticated();
        return ApiFailure(message);
    }
  }

  Future<void> logout() async {
    await _storage.setToken(null);
    state = const Unauthenticated();
  }
}
