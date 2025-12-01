import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../data/repositories/posts_repository.dart';
import '../../providers/locale_provider.dart';

class AboutContent {
  AboutContent({required this.title, required this.html});

  final String title;
  final String html;
}

final aboutContentProvider = FutureProvider.autoDispose<AboutContent?>((ref) async {
  _cacheFor(ref, const Duration(hours: 12));

  final repo = ref.read(postsRepositoryProvider);
  final lang = ref.read(localeProvider).languageCode;
  final res = await repo.getAbout(lang);
  return switch (res) {
    final ApiSuccess<Map<String, dynamic>> success => AboutContent(
        title: (success.data['title'] ?? '') as String,
        html: (success.data['content'] ?? '') as String,
      ),
    _ => null,
  };
});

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
