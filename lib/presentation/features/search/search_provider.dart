import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../data/repositories/posts_repository.dart';
import '../../providers/locale_provider.dart';

class SearchResultItem {
  SearchResultItem({
    required this.id,
    required this.title,
    required this.snippet,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String snippet;
  final String? imageUrl;
}

class SearchState {
  const SearchState({
    required this.query,
    required this.page,
    required this.size,
    required this.totalPages,
    required this.results,
    required this.isLoading,
    this.error,
  });

  final String query;
  final int page;
  final int size;
  final int totalPages;
  final List<SearchResultItem> results;
  final bool isLoading;
  final String? error;

  SearchState copyWith({
    String? query,
    int? page,
    int? size,
    int? totalPages,
    List<SearchResultItem>? results,
    bool? isLoading,
    String? error,
  }) {
    return SearchState(
      query: query ?? this.query,
      page: page ?? this.page,
      size: size ?? this.size,
      totalPages: totalPages ?? this.totalPages,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  factory SearchState.initial() => const SearchState(
        query: '',
        page: 0,
        size: 10,
        totalPages: 1,
        results: [],
        isLoading: false,
      );
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier(this._ref, this._repo) : super(SearchState.initial());

  final Ref _ref;
  final PostsRepository _repo;
  Timer? _debounce;

  void setQuery(String value) {
    state = state.copyWith(query: value, page: 0);
  }

  void changeSize(int size) {
    state = state.copyWith(size: size, page: 0);
    search();
  }

  void scheduleSearch(String value) {
    setQuery(value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      search();
    });
  }

  Future<void> search({int? page}) async {
    _debounce?.cancel();
    final nextPage = page ?? state.page;
    final trimmed = state.query.trim();
    final effectiveQuery = trimmed.length >= 3 ? trimmed : '';
    final warnShort = trimmed.isNotEmpty && trimmed.length < 3;

    state = state.copyWith(isLoading: true, error: warnShort ? 'Nhập tối thiểu 3 ký tự' : null, page: nextPage);

    final lang = _ref.read(localeProvider).languageCode;
    final res = await _repo.fetchPosts(page: nextPage, size: state.size, q: effectiveQuery, language: lang);

    switch (res) {
      case ApiSuccess<Map<String, dynamic>> success:
        final mapped = _mapToResults(success.data);
        state = state.copyWith(
          results: mapped.items,
          totalPages: mapped.totalPages,
          page: mapped.page,
          isLoading: false,
        );
      case ApiFailure():
        state = state.copyWith(
          isLoading: false,
          results: const [],
          error: 'Không tải được kết quả',
        );
    }
  }

  void nextPage() {
    if (state.page + 1 >= state.totalPages) return;
    search(page: state.page + 1);
  }

  void previousPage() {
    if (state.page == 0) return;
    search(page: state.page - 1);
  }

  _SearchMapped _mapToResults(Map<String, dynamic> data) {
    final rawList = (data['content'] ?? data['items'] ?? data['data'] ?? []) as List<dynamic>;
    final items = rawList.map((item) {
      final map = item as Map<String, dynamic>;
      final content = (map['content'] ?? '') as String;
      return SearchResultItem(
        id: (map['id'] ?? map['_id'] ?? '').toString(),
        title: (map['title'] ?? '') as String,
        snippet: _buildSnippet(content),
        imageUrl: _firstImage(content),
      );
    }).toList();

    return _SearchMapped(
      items: items,
      page: (data['number'] ?? data['page'] ?? 0) as int,
      totalPages: (data['totalPages'] ?? 1) as int,
    );
  }

  String _buildSnippet(String html) {
    final plain = html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
    if (plain.length <= 240) return plain;
    return '${plain.substring(0, 240)}...';
  }

  String? _firstImage(String html) {
    final match = RegExp(r'<img[^>]+src=["'']?([^"''> ]+)').firstMatch(html);
    return match != null ? match.group(1) : null;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

class _SearchMapped {
  _SearchMapped({required this.items, required this.page, required this.totalPages});
  final List<SearchResultItem> items;
  final int page;
  final int totalPages;
}

final searchProvider = StateNotifierProvider.autoDispose<SearchNotifier, SearchState>((ref) {
  final repo = ref.read(postsRepositoryProvider);
  final notifier = SearchNotifier(ref, repo);
  // Load initial data without query to show list
  unawaited(notifier.search());
  return notifier;
});
