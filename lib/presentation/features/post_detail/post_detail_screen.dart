import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'post_detail_provider.dart';

class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({super.key, required this.id});
  final String id;

  static const _accent = Color(0xFFE78A1F);
  static const _deep = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postAsync = ref.watch(postDetailProvider(id));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white.withOpacity(0.9) : Colors.grey.shade800;
    final mutedColor = isDark ? Colors.white70 : Colors.grey[700];
    final surface = isDark ? const Color(0xFF2A2A2A) : Colors.white;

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
      child: SafeArea(
        child: postAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => _Error(accent: _accent),
          data: (post) {
            if (post == null) return _Error(accent: _accent);
            return Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
                foregroundColor: isDark ? Colors.white : _deep,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : _deep),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/categories');
                    }
                  },
                ),
                title: Text(
                  post.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _accent.withOpacity(isDark ? 0.3 : 0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 4, height: 24, decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(4))),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              post.title,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'serif',
                                    color: isDark ? Colors.white : _deep,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 16, color: isDark ? Colors.white60 : Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            post.date,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
                          ),
                          const SizedBox(width: 14),
                          Icon(Icons.person_outline, size: 16, color: isDark ? Colors.white60 : Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            post.author.isEmpty ? 'Ẩn danh' : post.author,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Html(
                        data: post.html,
                        style: {
                          'body': Style(
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            color: textColor,
                            fontSize: FontSize(15),
                            lineHeight: LineHeight.number(1.6),
                          ),
                          'p': Style(color: textColor),
                          'span': Style(color: textColor),
                          'li': Style(color: textColor),
                          'strong': Style(color: textColor),
                          'b': Style(color: textColor),
                          'em': Style(color: textColor),
                          'h1': Style(color: textColor),
                          'h2': Style(color: textColor),
                          'h3': Style(color: textColor),
                          'h4': Style(color: textColor),
                          'h5': Style(color: textColor),
                          'h6': Style(color: textColor),
                          'img': Style(
                            // width: Width(100, Unit.percent),
                            display: Display.block,
                            margin: Margins.only(bottom: 12),
                          ),
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: accent, size: 32),
          const SizedBox(height: 8),
          Text('Không tải được bài viết', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
