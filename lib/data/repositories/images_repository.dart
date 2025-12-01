import 'dart:developer' as developer;

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../../presentation/providers/locale_provider.dart';

final imagesRepositoryProvider = Provider<ImagesRepository>((ref) {
  final locale = ref.watch(localeProvider).languageCode;
  final dio = DioClient(
    tokenProvider: ref.watch(tokenStorageProvider).getToken,
    localeProvider: () => locale,
  );
  return ImagesRepository(dio);
});

class ImagesRepository {
  ImagesRepository(this._dio);
  final DioClient _dio;

  Future<ApiResult<Map<String, dynamic>>> fetchImages({
    String? ethnic,
    String search = '',
    String? language,
    int page = 0,
    int size = 10,
  }) async {
    try {
      // 📝 Log request parameters
      final queryParams = {
        if (ethnic != null) 'ethnic': ethnic,
        if (search.isNotEmpty) 'search': search,
        if (language != null) 'language': language,
        'page': page,
        'size': size,
      };
      
      developer.log(
        '🔵 [API REQUEST] Fetching images',
        name: 'ImagesRepository',
        error: 'Params: $queryParams',
      );
      
      final res = await _dio.client.get('/api/images', queryParameters: queryParams);
      
      // 📝 Log response data
      final data = Map<String, dynamic>.from(res.data);
      final contentLength = (data['content'] as List?)?.length ?? 0;
      final totalPages = data['totalPages'] ?? 0;
      final totalElements = data['totalElements'] ?? 0;
      
      developer.log(
        '✅ [API SUCCESS] Images loaded',
        name: 'ImagesRepository',
        error: 'Items: $contentLength, Page: $page/$totalPages, Total: $totalElements',
      );
      
      // 📝 Log first item for debugging
      if (contentLength > 0) {
        final firstItem = (data['content'] as List)[0];
        developer.log(
          '📸 [FIRST ITEM] Sample data',
          name: 'ImagesRepository',
          error: 'ID: ${firstItem['id']}, Name: ${firstItem['name']}, URL: ${firstItem['url']}, Thumbnail: ${firstItem['thumbnailUrl']}',
        );
      }
      
      return ApiSuccess(data);
    } catch (error, stackTrace) {
      // 📝 Log error details
      developer.log(
        '❌ [API ERROR] Failed to load images',
        name: 'ImagesRepository',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiFailure('Failed to load images');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getImage(String id) async {
    try {
      final res = await _dio.client.get('/api/images/$id');
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load image');
    }
  }
}
