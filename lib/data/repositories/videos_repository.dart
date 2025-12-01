import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../../presentation/providers/locale_provider.dart';

final videosRepositoryProvider = Provider<VideosRepository>((ref) {
  final locale = ref.watch(localeProvider).languageCode;
  final dio = DioClient(
    tokenProvider: ref.watch(tokenStorageProvider).getToken,
    localeProvider: () => locale,
  );
  return VideosRepository(dio);
});

class VideosRepository {
  VideosRepository(this._dio);
  final DioClient _dio;

  Future<ApiResult<Map<String, dynamic>>> fetchVideos({
    int page = 0,
    int size = 10,
    String? language,
  }) async {
    try {
      final res = await _dio.client.get('/api/videos', queryParameters: {
        'page': page,
        'size': size,
        if (language != null) 'language': language,
      });
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load videos');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> fetch360({
    int page = 0,
    int size = 10,
  }) async {
    try {
      final res = await _dio.client.get('/api/ggdrive/360-images', queryParameters: {
        'page': page,
        'size': size,
      });
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load 360 media');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> fetch3d({
    int page = 0,
    int size = 10,
  }) async {
    try {
      final res = await _dio.client.get('/api/ggdrive/3d-images', queryParameters: {
        'page': page,
        'size': size,
      });
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load 3D media');
    }
  }
}
