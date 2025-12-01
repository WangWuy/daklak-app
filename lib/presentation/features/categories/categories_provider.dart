import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_result.dart';
import '../../../data/repositories/posts_repository.dart';
import '../../providers/locale_provider.dart';

class CategoryInfo {
  const CategoryInfo({
    required this.key,
    required this.title,
    required this.description,
    required this.emoji,
  });

  final String key;
  final String title;
  final String description;
  final String emoji;
}

class CategoryPost {
  CategoryPost({
    required this.id,
    required this.title,
    required this.date,
    required this.views,
    required this.excerpt,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String date;
  final String views;
  final String excerpt;
  final String? imageUrl;
}

class CategoryFeed {
  CategoryFeed({required this.category, required this.posts});
  final String category;
  final List<CategoryPost> posts;
}

final categoryInfos = [
  const CategoryInfo(
    key: 'EDE',
    title: 'Nhà dài Ê Đê',
    description:
        'Không gian sống của người Ê Đê với kiến trúc nhà dài và hoa văn đặc trưng.',
    emoji: '🏠',
  ),
  const CategoryInfo(
    key: 'JRAI',
    title: 'Nhà dài Gia Rai',
    description:
        'Tìm hiểu đời sống cộng đồng Gia Rai và những nghi lễ văn hóa độc đáo.',
    emoji: '🏘️',
  ),
  const CategoryInfo(
    key: 'MNONG',
    title: 'Nhà dài M\'nông',
    description:
        'Khám phá phong tục sinh hoạt của người M\'nông tại Tây Nguyên.',
    emoji: '🏡',
  ),
];

final categoryPostsProvider = FutureProvider.autoDispose
    .family<CategoryFeed?, String>((ref, category) async {
  // Keep provider alive for 12h so switching tabs won't refetch.
  _cacheFor(ref, const Duration(hours: 12));

  final repo = ref.read(postsRepositoryProvider);
  final lang = ref.read(localeProvider).languageCode;
  final res = await repo.fetchPostsByCategory(
      category: category, page: 0, size: 5, language: lang);

  return switch (res) {
    final ApiSuccess<Map<String, dynamic>> success =>
      _mapToFeed(category, success.data),
    _ => null,
  };
});

CategoryFeed _mapToFeed(String category, Map<String, dynamic> data) {
  final items =
      (data['content'] ?? data['items'] ?? data['data'] ?? []) as List<dynamic>;
  final posts = items.map((item) {
    final map = item as Map<String, dynamic>;
    final rawContent = (map['content'] ?? map['description'] ?? '') as String;
    
    // Try to get image from explicit fields first, fallback to content
    final explicitImage = (map['thumbnailUrl'] ?? map['imageUrl'] ?? map['thumbnail'] ?? map['cover'] ?? map['image'] ?? '') as String;
    final image = explicitImage.isNotEmpty ? explicitImage : _firstImage(rawContent);
    final normalized = _normalizeImageUrl(image);
    
    return CategoryPost(
      id: (map['id'] ?? map['_id'] ?? '').toString(),
      title: (map['title'] ?? '') as String,
      date: (map['date'] ?? map['createdAt'])?.toString() ?? '',
      views: (map['views'] ?? map['viewCount'] ?? 0).toString(),
      excerpt: _plainText(rawContent),
      imageUrl: normalized,
    );
  }).toList();

  return CategoryFeed(category: category, posts: posts);
}

String _plainText(String html) {
  final stripped = html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  if (stripped.length <= 160) return stripped;
  return '${stripped.substring(0, 160)}...';
}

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
