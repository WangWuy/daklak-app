import 'dart:convert';

import 'package:dio/dio.dart';

import '../storage/app_prefs.dart';

/// Caches GET responses so we only hit the API again after a 12h TTL.
class ApiCacheManager {
  ApiCacheManager({Duration ttl = const Duration(hours: 12)}) : _ttl = ttl;

  final Duration _ttl;
  static const _prefix = 'api_cache_v1:';

  Future<Response<dynamic>?> getCachedResponse(
    RequestOptions options, {
    bool ignoreTtl = false,
  }) async {
    await AppPrefs.instance.init();
    final key = _cacheKey(options);
    final raw = AppPrefs.instance.getString(key);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final ts = decoded['ts'] as int?;
      if (ts == null) return null;

      final cachedAt = DateTime.fromMillisecondsSinceEpoch(ts);
      final isExpired = DateTime.now().difference(cachedAt) > _ttl;
      if (isExpired && !ignoreTtl) return null;

      return Response<dynamic>(
        data: decoded['data'],
        statusCode: decoded['status'] as int? ?? 200,
        requestOptions: options,
        extra: {
          ...options.extra,
          'cached': true,
        },
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveResponse(Response<dynamic> response) async {
    if (response.requestOptions.method.toUpperCase() != 'GET') return;
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) return;

    await AppPrefs.instance.init();
    final payload = jsonEncode({
      'ts': DateTime.now().millisecondsSinceEpoch,
      'status': statusCode,
      'data': response.data,
    });
    final key = _cacheKey(response.requestOptions);
    await AppPrefs.instance.setString(key, payload);
  }

  String _cacheKey(RequestOptions options) {
    final normalizedQuery = _normalizedQuery(options.queryParameters);
    final language = options.headers['Accept-Language']?.toString() ?? '';
    return '$_prefix${options.method}:${options.path}?$normalizedQuery|$language';
  }

  String _normalizedQuery(Map<String, dynamic> params) {
    if (params.isEmpty) return '';
    final entries = params.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final normalized = <String, String>{};
    for (final entry in entries) {
      final value = entry.value;
      if (value == null) continue;
      normalized[entry.key] = value.toString();
    }
    return Uri(queryParameters: normalized).query;
  }
}
