import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/network/api_result.dart';
import '../../core/network/dio_client.dart';
import '../../presentation/providers/locale_provider.dart';
import '../../core/storage/token_storage.dart';

final postsRepositoryProvider = Provider<PostsRepository>((ref) {
  final locale = ref.watch(localeProvider).languageCode;
  final dio = DioClient(
    tokenProvider: ref.watch(tokenStorageProvider).getToken,
    localeProvider: () => locale,
  );
  return PostsRepository(dio);
});

class PostsRepository {
  PostsRepository(this._dio);
  final DioClient _dio;

  Future<ApiResult<Map<String, dynamic>>> fetchPosts({
    int page = 0,
    int size = 5,
    String q = '',
    String? language,
  }) async {
    try {
      final res = await _dio.client.get('/api/posts', queryParameters: {
        'page': page,
        'size': size,
        if (q.isNotEmpty) 'q': q,
        if (language != null) 'language': language,
      });
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (e) {
      return const ApiFailure('Failed to load posts');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> fetchPostsByCategory({
    required String category,
    int page = 0,
    int size = 5,
    String? language,
  }) async {
    try {
      final res = await _dio.client.get('/api/posts', queryParameters: {
        'page': page,
        'size': size,
        'category': category,
        if (language != null) 'lang': language,
      });
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load category posts');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getHome(String lang) async {
    try {
      final res = await _dio.client.get('/api/posts/home', queryParameters: {'lang': lang});
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load home content');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getAbout(String lang) async {
    try {
      final res = await _dio.client.get('/api/posts/about', queryParameters: {'lang': lang});
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load about content');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getPost(String id) async {
    try {
      final res = await _dio.client.get('/api/posts/$id');
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load post');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> getNews(String lang) async {
    try {
      final res = await _dio.client.get('/api/posts/news', queryParameters: {'lang': lang});
      return ApiSuccess(Map<String, dynamic>.from(res.data));
    } catch (_) {
      return const ApiFailure('Failed to load news');
    }
  }
}
