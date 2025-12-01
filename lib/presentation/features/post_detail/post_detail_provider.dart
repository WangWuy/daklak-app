import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../data/repositories/posts_repository.dart';

class PostDetail {
  PostDetail({
    required this.id,
    required this.title,
    required this.html,
    required this.date,
    required this.author,
  });

  final String id;
  final String title;
  final String html;
  final String date;
  final String author;
}

final postDetailProvider = FutureProvider.family.autoDispose<PostDetail?, String>((ref, id) async {
  final repo = ref.read(postsRepositoryProvider);
  final res = await repo.getPost(id);
  return switch (res) {
    final ApiSuccess<Map<String, dynamic>> success => _mapToDetail(success.data),
    _ => null,
  };
});

PostDetail _mapToDetail(Map<String, dynamic> data) {
  return PostDetail(
    id: (data['id'] ?? '').toString(),
    title: (data['title'] ?? '') as String,
    html: (data['content'] ?? '') as String,
    date: (data['date'] ?? data['createdAt'] ?? '') as String,
    author: (data['author'] ?? data['createdBy'] ?? '') as String,
  );
}
