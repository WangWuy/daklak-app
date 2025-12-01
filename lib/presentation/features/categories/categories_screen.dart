import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'categories_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  static const _accent = Color(0xFFE78A1F);
  static const _deep = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A1A1A), const Color(0xFF0F0F0F), const Color(0xFF1F1F1F)]
              : [const Color(0xFFF8F5ED), Colors.white, const Color(0xFFFBE8D8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(accent: _accent),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                for (final info in categoryInfos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CategoryCard(
                      info: info,
                      accent: _accent,
                      deep: _deep,
                      feed: ref.watch(categoryPostsProvider(info.key)),
                      onRetry: () => ref.refresh(categoryPostsProvider(info.key)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF111827)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(color: accent, width: 3),
        ),
      ),
      child: Center(
        child: Text(
          'Danh mục nhà dài',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'serif',
              ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.info,
    required this.feed,
    required this.accent,
    required this.deep,
    required this.onRetry,
  });
  final CategoryInfo info;
  final AsyncValue<CategoryFeed?> feed;
  final Color accent;
  final Color deep;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white.withOpacity(0.9) : Colors.grey.shade800;
    final mutedColor = isDark ? Colors.white70 : (Colors.grey[700] ?? Colors.grey);
    final surface = isDark ? const Color(0xFF2A2A2A) : Colors.white.withOpacity(0.95);

    return Material(
      color: surface,
      elevation: 8,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(info.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    info.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFamily: 'serif',
                          color: isDark ? Colors.white : deep,
                        ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  color: accent,
                  tooltip: 'Tải lại',
                  onPressed: onRetry,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              info.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
            ),
            const SizedBox(height: 10),
            feed.when(
              loading: () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Đang tải bài viết...',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
                    ),
                  ],
                ),
              ),
              error: (_, __) => _ErrorRow(accent: accent),
              data: (data) {
                if (data == null || data.posts.isEmpty) {
                  return _EmptyRow(accent: accent);
                }
                return Column(
                  children: [
                    for (final post in data.posts.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PostItem(post: post, accent: accent, textColor: textColor, mutedColor: mutedColor, isDark: isDark),
                      ),
                    if (data.posts.length > 3)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '+${data.posts.length - 3} bài khác',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: accent, fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PostItem extends StatelessWidget {
  const _PostItem({
    required this.post,
    required this.accent,
    required this.textColor,
    required this.mutedColor,
    required this.isDark,
  });
  final CategoryPost post;
  final Color accent;
  final Color textColor;
  final Color mutedColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: post.id.isNotEmpty ? () => context.go('/post/${post.id}') : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 80,
              height: 80,
              child: post.imageUrl != null && post.imageUrl!.isNotEmpty
                  ? Image.network(
                      post.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _ImagePlaceholder(accent: accent),
                    )
                  : _ImagePlaceholder(accent: accent),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 20,
                      decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(4)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        post.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFamily: 'serif',
                              color: textColor,
                            ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  post.excerpt,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor, height: 1.35),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14, color: isDark ? Colors.white60 : Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(post.date, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: mutedColor)),
                    const SizedBox(width: 12),
                    Icon(Icons.remove_red_eye_outlined, size: 14, color: accent),
                    const SizedBox(width: 4),
                    Text(post.views, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
      child: Center(
        child: Icon(Icons.image_outlined, color: accent.withOpacity(0.6)),
      ),
    );
  }
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white70 : Colors.grey[700];

    return Row(
      children: [
        Icon(Icons.error_outline, color: accent),
        const SizedBox(width: 8),
        Text(
          'Không tải được bài viết',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white70 : Colors.grey[700];

    return Row(
      children: [
        Icon(Icons.menu_book_outlined, color: accent),
        const SizedBox(width: 8),
        Text(
          'Chưa có bài viết nào',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
        ),
      ],
    );
  }
}
