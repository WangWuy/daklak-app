import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'about_provider.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  static const _accent = Color(0xFFE78A1F);
  static const _accentDark = Color(0xFFC56A0F);
  static const _deep = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aboutAsync = ref.watch(aboutContentProvider);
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(accent: _accent),
            const SizedBox(height: 16),
            aboutAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _ErrorCard(accent: _accent),
              ),
              data: (content) => content == null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _ErrorCard(accent: _accent),
                    )
                  : _AboutContentCard(content: content, accent: _accent, deep: _deep),
            ),
            const SizedBox(height: 16),
            _Contact(accent: _accent, accentDark: _accentDark),
          ],
        ),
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
      width: double.infinity,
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
          'Giới thiệu chung',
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

class _AboutContentCard extends StatelessWidget {
  const _AboutContentCard({required this.content, required this.accent, required this.deep});
  final AboutContent content;
  final Color accent;
  final Color deep;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white.withOpacity(0.9) : Colors.grey.shade800;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _Card(
        borderColor: accent.withOpacity(0.2),
        background: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        shadow: const BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 4, height: 22, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    content.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'serif',
                          color: isDark ? Colors.white : deep,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Html(
              data: content.html,
              style: {
                'body': Style(
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                  color: textColor,
                  fontSize: FontSize(15),
                  lineHeight: LineHeight.number(1.55),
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
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return _Card(
      borderColor: accent.withOpacity(0.2),
      background: isDark ? const Color(0xFF2A2A2A) : Colors.white,
      shadow: const BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 6)),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Không tải được nội dung.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({required this.accent, required this.accentDark});
  final Color accent;
  final Color accentDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        elevation: 10,
        shadowColor: accent.withOpacity(0.35),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              colors: [accent, accentDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Liên hệ với chúng tôi',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: 'serif',
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '📧 info@baotangdaklak.vn | 📞 0262.3852.009',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.9)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.borderColor, this.background = Colors.white, this.shadow});

  final Widget child;
  final Color? borderColor;
  final Color background;
  final BoxShadow? shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: borderColor != null ? Border.all(color: borderColor!, width: 1.4) : null,
        boxShadow: shadow != null ? [shadow!] : null,
      ),
      child: child,
    );
  }
}
