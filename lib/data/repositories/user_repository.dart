import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../../presentation/providers/locale_provider.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final locale = ref.watch(localeProvider).languageCode;
  final dio = DioClient(
    tokenProvider: ref.watch(tokenStorageProvider).getToken,
    localeProvider: () => locale,
  );
  return UserRepository(dio);
});

class UserRepository {
  UserRepository(this._dio);
  final DioClient _dio;

  Future<ApiResult<Map<String, dynamic>>> getMe() async {
    try {
      final res = await _dio.client.get('/api/users/profile');
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load profile');
    }
  }

  Future<ApiResult<void>> changePassword(Map<String, dynamic> payload) async {
    try {
      await _dio.client.put('/api/users/change-password', data: payload);
      return const ApiSuccess(null);
    } catch (_) {
      return const ApiFailure('Failed to change password');
    }
  }
}
