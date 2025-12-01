import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  static const _accent = Color(0xFFE78A1F);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  final _tags = const ['Kiến trúc', 'Văn hóa', 'Tây Nguyên', 'Ê Đê', 'Gia Rai'];
  final _recent = const ['Nhà dài Ê Đê', 'Kiến trúc truyền thống'];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(searchProvider).query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white.withOpacity(0.9) : Colors.grey.shade800;
    final mutedColor = isDark ? Colors.white70 : Colors.grey[700];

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
          SafeArea(
            bottom: false,
            child: _SearchHeader(accent: SearchScreen._accent),
          ),
          if (state.isLoading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _SearchBox(
                  accent: SearchScreen._accent,
                  controller: _controller,
                  onChanged: notifier.scheduleSearch,
                  onSubmitted: (_) => notifier.search(),
                  onSearch: notifier.search,
                ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: SearchScreen._accent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.error!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                _SectionTitle(accent: SearchScreen._accent, label: 'Tìm kiếm phổ biến'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tag in _tags)
                      _TagChip(
                        label: '#$tag',
                        accent: SearchScreen._accent,
                        selected: state.query.contains(tag),
                        onTap: () {
                          final text = tag;
                          _controller.text = text;
                          _controller.selection = TextSelection.collapsed(offset: text.length);
                          notifier.setQuery(text);
                          notifier.search();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionTitle(accent: SearchScreen._accent, label: 'Tìm kiếm gần đây'),
                const SizedBox(height: 8),
                for (final term in _recent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _RecentItem(
                      term: term,
                      accent: SearchScreen._accent,
                      textColor: textColor,
                      isDark: isDark,
                      onTap: () {
                        _controller.text = term;
                        _controller.selection = TextSelection.collapsed(offset: term.length);
                        notifier.setQuery(term);
                        notifier.search();
                      },
                    ),
                  ),
                const SizedBox(height: 12),
                _SectionTitle(accent: SearchScreen._accent, label: 'Kết quả'),
                const SizedBox(height: 8),
                if (state.results.isEmpty && !state.isLoading)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? Colors.white24 : Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_off, color: isDark ? Colors.white60 : Colors.grey.shade500),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Không có kết quả. Thử từ khóa khác.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final item in state.results)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ResultCard(accent: SearchScreen._accent, item: item, textColor: textColor, mutedColor: mutedColor ?? Colors.grey, isDark: isDark),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Trang ${state.page + 1}/${state.totalPages}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: mutedColor),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: state.page > 0 ? notifier.previousPage : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        IconButton(
                          onPressed: state.page + 1 < state.totalPages ? notifier.nextPage : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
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

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.accent});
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
      child: Column(
        children: [
          Text(
            'Tìm kiếm',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'serif',
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tìm kiếm bài viết, hình ảnh...',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.accent,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onSearch,
  });
  final Color accent;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white70 : Colors.grey[600];
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(Icons.search, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              cursorColor: accent,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Nhập từ khóa (từ 3 ký tự)...',
                isDense: true,
                hintStyle: TextStyle(color: mutedColor),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: onSearch,
              icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.accent, required this.label});
  final Color accent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFamily: 'serif',
                color: isDark ? Colors.white : null,
              ),
        ),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.accent, this.selected = false, required this.onTap});
  final String label;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected ? accent : (isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade50);
    final fg = selected ? Colors.white : (isDark ? Colors.white70 : Colors.grey.shade700);
    final border = selected ? accent : (isDark ? Colors.white24 : Colors.grey.shade300);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withOpacity(0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _RecentItem extends StatelessWidget {
  const _RecentItem({
    required this.term,
    required this.accent,
    required this.onTap,
    required this.textColor,
    required this.isDark,
  });
  final String term;
  final Color accent;
  final VoidCallback onTap;
  final Color textColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
      elevation: 4,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.search, color: isDark ? Colors.white60 : Colors.grey.shade500, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  term,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textColor),
                ),
              ),
              Icon(Icons.chevron_right, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.accent,
    required this.item,
    required this.textColor,
    required this.mutedColor,
    required this.isDark,
  });
  final Color accent;
  final SearchResultItem item;
  final Color textColor;
  final Color mutedColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
      elevation: 4,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: item.id.isNotEmpty ? () => context.go('/post/${item.id}') : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    item.imageUrl!,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _ImagePlaceholder(accent: accent),
                  ),
                )
              else
                _ImagePlaceholder(accent: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFamily: 'serif',
                            color: textColor,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.snippet,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Xem chi tiết',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: isDark ? Colors.white : accent,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: isDark ? Colors.white : accent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? Colors.white24 : Colors.grey.shade200),
      ),
      child: Icon(Icons.article, color: accent.withOpacity(0.7)),
    );
  }
}
