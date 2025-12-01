import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../data/repositories/images_repository.dart';
import '../../../data/repositories/videos_repository.dart';
import '../../providers/locale_provider.dart';

enum MediaMode { images, videos }

class GalleryMedia {
  GalleryMedia({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.mediaUrl,
    required this.type,
    this.description,
    this.isVideo = false,
  });

  final String id;
  final String title;
  final String thumbnailUrl;
  final String mediaUrl;
  final String type;
  final String? description;
  final bool isVideo;

  String get displayImage => thumbnailUrl.isNotEmpty ? thumbnailUrl : mediaUrl;
}

class GalleryState {
  const GalleryState({
    required this.activeEthnic,
    required this.items,
    required this.page,
    required this.totalPages,
    required this.isLoading,
    required this.isLoadingMore,
    required this.mediaMode,
    this.error,
  });

  final String activeEthnic;
  final List<GalleryMedia> items;
  final int page;
  final int totalPages;
  final bool isLoading;
  final bool isLoadingMore;
  final MediaMode mediaMode;
  final String? error;

  bool get canLoadMore => page + 1 < totalPages;

  GalleryState copyWith({
    String? activeEthnic,
    List<GalleryMedia>? items,
    int? page,
    int? totalPages,
    bool? isLoading,
    bool? isLoadingMore,
    MediaMode? mediaMode,
    String? error,
  }) {
    return GalleryState(
      activeEthnic: activeEthnic ?? this.activeEthnic,
      items: items ?? this.items,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      mediaMode: mediaMode ?? this.mediaMode,
      error: error,
    );
  }

  factory GalleryState.initial() => const GalleryState(
        activeEthnic: 'EDE',
        items: [],
        page: 0,
        totalPages: 1,
        isLoading: true,
        isLoadingMore: false,
        mediaMode: MediaMode.images,
      );
}

class GalleryNotifier extends StateNotifier<GalleryState> {
  GalleryNotifier(this._ref, this._imagesRepo, this._videosRepo) : super(GalleryState.initial()) {
    _load();
    _localeSub = _ref.listen(localeProvider, (_, __) {
      refresh();
    });
  }

  final Ref _ref;
  final ImagesRepository _imagesRepo;
  final VideosRepository _videosRepo;
  late final ProviderSubscription _localeSub;

  @override
  void dispose() {
    _localeSub.close();
    super.dispose();
  }

  Future<void> switchEthnic(String ethnic) async {
    if (state.mediaMode == MediaMode.videos || state.activeEthnic == ethnic) return;
    state = state.copyWith(
      activeEthnic: ethnic,
      items: const [],
      page: 0,
      totalPages: 1,
      isLoading: true,
      isLoadingMore: false,
      error: null,
    );
    await _load();
  }

  Future<void> switchMode(MediaMode mode) async {
    if (state.mediaMode == mode) return;
    state = GalleryState(
      activeEthnic: state.activeEthnic,
      items: const [],
      page: 0,
      totalPages: 1,
      isLoading: true,
      isLoadingMore: false,
      mediaMode: mode,
      error: null,
    );
    await _load();
  }

  Future<void> refresh() async {
    state = state.copyWith(
      items: const [],
      page: 0,
      totalPages: 1,
      isLoading: true,
      isLoadingMore: false,
      error: null,
    );
    await _load();
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.isLoading || !state.canLoadMore) return;
    state = state.copyWith(isLoadingMore: true, error: null);
    await _load(page: state.page + 1, append: true);
  }

  Future<void> _load({int page = 0, bool append = false}) async {
    final lang = _ref.read(localeProvider).languageCode;
    
    // 📝 Log loading start
    print('🔄 [GALLERY] Loading ${state.mediaMode == MediaMode.images ? "images" : "videos"}...');
    print('   Ethnic: ${state.activeEthnic}, Page: $page, Language: $lang, Append: $append');
    
    switch (state.mediaMode) {
      case MediaMode.images:
        final res = await _imagesRepo.fetchImages(
          ethnic: state.activeEthnic,
          page: page,
          size: 10,
          language: lang,
        );
        _handleResult(res, append, isVideo: false);
        break;
      case MediaMode.videos:
        final res = await _videosRepo.fetchVideos(
          page: page,
          size: 10,
          language: lang,
        );
        _handleResult(res, append, isVideo: true);
        break;
    }
  }

  void _handleResult(ApiResult<Map<String, dynamic>> res, bool append, {required bool isVideo}) {
    switch (res) {
      case ApiSuccess<Map<String, dynamic>> success:
        final mapped = isVideo ? _mapToVideos(success.data) : _mapToImages(success.data);
        final combined = append ? [...state.items, ...mapped.items] : mapped.items;
        state = state.copyWith(
          items: combined,
          page: mapped.page,
          totalPages: mapped.totalPages,
          isLoading: false,
          isLoadingMore: false,
          error: null,
        );
      case ApiFailure():
        state = state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          error: isVideo ? 'Không tải được video' : 'Không tải được hình ảnh',
        );
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 🔧 TẠM THỜI: CHUYỂN ĐỔI LINK TRỰC TIẾP GOOGLE DRIVE
  // ═══════════════════════════════════════════════════════════════════════════
  // TODO: Xóa hàm này khi API trả về link trực tiếp cho ảnh/video
  // 
  // Hành vi hiện tại:
  //   - API trả về: http://localhost:9090/api/ggdrive/proxy/drive?id=xxx
  //   - Hàm này chuyển đổi thành: https://drive.google.com/uc?export=view&id=xxx
  //
  // Hành vi tương lai (khi API được cập nhật):
  //   - API nên trả về link trực tiếp (Google Drive hoặc CDN khác)
  //   - Xóa hàm này và sử dụng trực tiếp URL từ API
  //
  // Các file cần cập nhật khi xóa phần này:
  //   1. File này (gallery_provider.dart): Xóa _convertToGoogleDriveUrl()
  //   2. _mapToImages(): Xóa phần chuyển đổi, dùng trực tiếp URL từ API
  //   3. _mapToVideos(): Xóa phần chuyển đổi, dùng trực tiếp URL từ API
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Hàm hỗ trợ lấy ID Google Drive từ proxy URL và chuyển thành link trực tiếp
  String _convertToGoogleDriveUrl(String url) {
    if (url.isEmpty) return url;
    
    // Kiểm tra xem có phải là proxy URL không: http://localhost:9090/api/ggdrive/proxy/drive?id=xxx
    if (url.contains('/api/ggdrive/proxy/drive?id=')) {
      try {
        final uri = Uri.parse(url);
        final driveId = uri.queryParameters['id'];
        
        if (driveId != null && driveId.isNotEmpty) {
          // Sử dụng định dạng URL xem/tải trực tiếp của Google Drive
          // Định dạng này hoạt động cho cả ảnh và video
          final directUrl = 'https://drive.google.com/uc?export=view&id=$driveId';
          print('🔄 [URL CONVERT] Proxy → Direct');
          print('   From: $url');
          print('   To: $directUrl');
          return directUrl;
        }
      } catch (e) {
        print('⚠️ [URL CONVERT] Failed to parse URL: $url');
      }
    }
    
    // Trả về URL gốc nếu không phải là proxy URL
    return url;
  }

  _MappedMedia _mapToImages(Map<String, dynamic> data) {
    // 📝 Log raw API response structure
    print('📦 [MAPPING] Raw API response keys: ${data.keys.toList()}');
    
    final rawList = (data['content'] ?? data['items'] ?? data['data'] ?? []) as List<dynamic>;
    
    print('📦 [MAPPING] Found ${rawList.length} items in response');
    
    final list = rawList.map((item) {
      final map = item as Map<String, dynamic>;
      
      // ─────────────────────────────────────────────────────────────────────
      // 🔧 TẠM THỜI: CHUYỂN ĐỔI URL GOOGLE DRIVE CHO ẢNH
      // ─────────────────────────────────────────────────────────────────────
      // TODO: Khi API được cập nhật để trả về link trực tiếp, thay thế khối này bằng:
      //
      // final thumb = (map['thumbnailUrl'] ?? map['url'] ?? '').toString();
      // final media = (map['url'] ?? map['imageUrl'] ?? '').toString();
      //
      // Triển khai hiện tại (TẠM THỜI):
      // ─────────────────────────────────────────────────────────────────────
      
      // Lấy media URL (ưu tiên trường 'url' chứa proxy URL)
      final mediaOriginal = (map['url'] ?? map['imageUrl'] ?? map['downloadUrl'] ?? '').toString();
      
      // 🔄 Chuyển đổi proxy URL sang link trực tiếp Google Drive
      final media = _convertToGoogleDriveUrl(mediaOriginal);
      
      // ✅ Sử dụng cùng một URL Google Drive cho cả thumbnail và media
      // Điều này đảm bảo việc tải nhất quán từ Google Drive
      final thumb = media;
      
      // ─────────────────────────────────────────────────────────────────────
      // KẾT THÚC KHỐI TẠM THỜI
      // ─────────────────────────────────────────────────────────────────────
      
      print('🔗 [URL] Using Google Drive URL for both thumbnail and media: $media');
      
      return GalleryMedia(
        id: (map['id'] ?? map['_id'] ?? '').toString(),
        title: (map['name'] ?? map['title'] ?? 'Hình ảnh').toString(),
        thumbnailUrl: thumb,
        mediaUrl: media,
        type: (map['type'] ?? '').toString(),
        description: (map['description'] ?? '') as String?,
        isVideo: false,
      );
    }).toList();
    
    // 📝 Log first mapped item
    if (list.isNotEmpty) {
      final first = list.first;
      print('📸 [MAPPED ITEM] First item:');
      print('   ID: ${first.id}');
      print('   Title: ${first.title}');
      print('   Type: ${first.type}');
      print('   Thumbnail: ${first.thumbnailUrl}');
      print('   Media URL: ${first.mediaUrl}');
    }

    final result = _MappedMedia(
      items: list,
      page: (data['number'] ?? data['page'] ?? 0) as int,
      totalPages: (data['totalPages'] ?? 1) as int,
    );
    
    print('✅ [MAPPING] Complete - Page ${result.page + 1}/${result.totalPages}, Items: ${result.items.length}');
    
    return result;
  }

  _MappedMedia _mapToVideos(Map<String, dynamic> data) {
    final rawList = (data['content'] ?? data['items'] ?? data['data'] ?? []) as List<dynamic>;
    final list = rawList.map((item) {
      final map = item as Map<String, dynamic>;
      
      // Lấy video URL (ưu tiên trường 'url' chứa proxy URL)
      final videoUrlOriginal = (map['url'] ?? map['videoUrl'] ?? map['sourceUrl'] ?? map['fileUrl'] ?? map['link'] ?? '').toString();
      
      // Chuyển đổi proxy URL sang link trực tiếp Google Drive
      final videoUrl = _convertToGoogleDriveUrl(videoUrlOriginal);
      
      // ✅ Sử dụng cùng một URL Google Drive cho cả thumbnail và video
      // Điều này đảm bảo việc tải nhất quán từ Google Drive
      final thumb = videoUrl;
      
      print('🔗 [VIDEO URL] Using Google Drive URL for both thumbnail and video: $videoUrl');
      
      return GalleryMedia(
        id: (map['id'] ?? map['_id'] ?? '').toString(),
        title: (map['title'] ?? map['name'] ?? 'Video').toString(),
        thumbnailUrl: thumb,
        mediaUrl: videoUrl,
        type: (map['type'] ?? 'VIDEO').toString(),
        description: (map['description'] ?? '') as String?,
        isVideo: true,
      );
    }).toList();

    return _MappedMedia(
      items: list,
      page: (data['number'] ?? data['page'] ?? 0) as int,
      totalPages: (data['totalPages'] ?? 1) as int,
    );
  }
}

class _MappedMedia {
  _MappedMedia({required this.items, required this.page, required this.totalPages});
  final List<GalleryMedia> items;
  final int page;
  final int totalPages;
}

final galleryProvider = StateNotifierProvider<GalleryNotifier, GalleryState>((ref) {
  final imagesRepo = ref.read(imagesRepositoryProvider);
  final videosRepo = ref.read(videosRepositoryProvider);
  return GalleryNotifier(ref, imagesRepo, videosRepo);
});
