import 'package:dio/dio.dart';

import '../config/env.dart';
import 'api_cache.dart';

typedef TokenProvider = Future<String?> Function();
typedef LocaleProvider = String Function();

class DioClient {
  DioClient({
    TokenProvider? tokenProvider,
    LocaleProvider? localeProvider,
  })  : _tokenProvider = tokenProvider,
        _localeProvider = localeProvider {
    _dio = Dio(
      BaseOptions(
        baseUrl: Env.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );

    final cache = ApiCacheManager();

    // 📝 Add logging interceptor FIRST
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('🌐 [HTTP REQUEST] ${options.method} ${options.uri}');
          print('   Headers: ${options.headers}');
          if (options.queryParameters.isNotEmpty) {
            print('   Query Params: ${options.queryParameters}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ [HTTP RESPONSE] ${response.statusCode} ${response.requestOptions.uri}');
          print('   Data type: ${response.data.runtimeType}');
          if (response.data is Map) {
            print('   Response keys: ${(response.data as Map).keys.toList()}');
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          print('❌ [HTTP ERROR] ${error.requestOptions.uri}');
          print('   Error: ${error.message}');
          print('   Status: ${error.response?.statusCode}');
          return handler.next(error);
        },
      ),
    );

    // Cache interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenProvider?.call();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final lang = _localeProvider?.call();
          if (lang != null && lang.isNotEmpty) {
            options.headers['Accept-Language'] = lang;
          }

          if (options.method.toUpperCase() == 'GET') {
            final cached = await cache.getCachedResponse(options);
            if (cached != null) {
              print('💾 [CACHE HIT] Using cached response for ${options.uri}');
              return handler.resolve(cached);
            }
          }

          return handler.next(options);
        },
        onResponse: (response, handler) async {
          await cache.saveResponse(response);
          print('💾 [CACHE SAVE] Saved response for ${response.requestOptions.uri}');
          return handler.next(response);
        },
        onError: (err, handler) async {
          if (err.requestOptions.method.toUpperCase() == 'GET') {
            final cached = await cache.getCachedResponse(err.requestOptions, ignoreTtl: true);
            if (cached != null) {
              print('💾 [CACHE FALLBACK] Using stale cache for ${err.requestOptions.uri}');
              return handler.resolve(cached);
            }
          }
          return handler.next(err);
        },
      ),
    );
  }

  late final Dio _dio;
  final TokenProvider? _tokenProvider;
  final LocaleProvider? _localeProvider;

  Dio get client => _dio;
}
