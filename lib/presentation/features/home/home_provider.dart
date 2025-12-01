import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_result.dart';
import '../../../data/repositories/posts_repository.dart';
import '../../providers/locale_provider.dart';

class HomeArticle {
  HomeArticle({
    required this.title,
    required this.date,
    required this.views,
    required this.imageUrl,
  });

  final String title;
  final String date;
  final String views;
  final String? imageUrl;
}

final homeArticlesProvider = FutureProvider.autoDispose<List<HomeArticle>>((ref) async {
  _cacheFor(ref, const Duration(hours: 12));

  final repo = ref.read(postsRepositoryProvider);
  final lang = ref.read(localeProvider).languageCode;

  final res = await repo.fetchPosts(page: 0, size: 5, language: lang);
  return switch (res) {
    final ApiSuccess<Map<String, dynamic>> success => _mapToArticles(success.data),
    _ => <HomeArticle>[],
  };
});

List<HomeArticle> _mapToArticles(Map<String, dynamic> data) {
  final list = (data['content'] ?? data['items'] ?? data['data'] ?? []) as List<dynamic>;
  return list.map((item) {
    final map = item as Map<String, dynamic>;
    
    // Debug: Print all available keys
    print('=== HOME ARTICLE DEBUG ===');
    print('Available keys: ${map.keys.toList()}');
    
    final explicitImage = (map['thumbnailUrl'] ?? map['imageUrl'] ?? map['thumbnail'] ?? map['cover'] ?? map['image'] ?? '') as String;
    final content = (map['content'] ?? '') as String;
    final image = explicitImage.isNotEmpty ? explicitImage : _firstImage(content);
    final normalized = _normalizeImageUrl(image);
    
    print('Explicit image: $explicitImage');
    print('Image from content: ${_firstImage(content)}');
    print('Final normalized: $normalized');
    print('========================');
    
    return HomeArticle(
      title: (map['title'] ?? '') as String,
      date: (map['date'] ?? map['createdAt'] ?? '') as String,
      views: (map['views'] ?? map['viewCount'] ?? '').toString(),
      imageUrl: normalized,
    );
  }).toList();
}

class HomeContent {
  HomeContent({required this.title, required this.html});

  final String title;
  final String html;
}

final homeContentProvider = FutureProvider.autoDispose<HomeContent?>((ref) async {
  _cacheFor(ref, const Duration(hours: 12));

  final repo = ref.read(postsRepositoryProvider);
  final lang = ref.read(localeProvider).languageCode;
  final res = await repo.getHome(lang);
  return switch (res) {
    final ApiSuccess<Map<String, dynamic>> success => HomeContent(
        title: (success.data['title'] ?? '') as String,
        html: (success.data['content'] ?? '') as String,
      ),
    _ => null,
  };
});

String? _firstImage(String html) {
  final match = RegExp(r'<img[^>]+src=["' ']?([^"' '> ]+)').firstMatch(html);
  return match != null ? match.group(1) : null;
}

String? _normalizeImageUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('http://') || url.startsWith('https://')) return url;
  if (url.startsWith('/')) return '${Env.baseUrl}$url';
  return url;
}

void _cacheFor(AutoDisposeRef ref, Duration duration) {
  final link = ref.keepAlive();
  Timer? timer;

  ref.onCancel(() {
    timer = Timer(duration, () => link.close());
  });

  ref.onResume(() {
    timer?.cancel();
  });

  ref.onDispose(() {
    timer?.cancel();
  });
}
