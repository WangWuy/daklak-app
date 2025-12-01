import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:video_player/video_player.dart';

import 'gallery_provider.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  static const _accent = Color(0xFFE78A1F);
  static const _ethnicTabs = [
    ('EDE', 'Ê Đê'),
    ('JRAI', 'Gia Rai'),
    ('MNONG', 'M\'nông'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(galleryProvider);
    final notifier = ref.read(galleryProvider.notifier);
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
            child: _GalleryHeader(
              accent: _accent,
              onReload: notifier.refresh,
              isLoading: state.isLoading,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: MediaMode.values.map((mode) {
                final isActive = state.mediaMode == mode;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(mode == MediaMode.images ? 'Hình ảnh' : 'Video'),
                    selected: isActive,
                    onSelected: (_) => notifier.switchMode(mode),
                    selectedColor: _accent,
                    labelStyle: TextStyle(
                      color: isActive ? Colors.white : textColor,
                      fontWeight: FontWeight.w700,
                    ),
                    backgroundColor: isDark ? Colors.white.withOpacity(0.06) : null,
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tab in _ethnicTabs)
                  ChoiceChip(
                    label: Text(tab.$2),
                    selected: state.mediaMode == MediaMode.images && state.activeEthnic == tab.$1,
                    onSelected: state.mediaMode == MediaMode.images ? (_) => notifier.switchEthnic(tab.$1) : null,
                    selectedColor: _accent,
                    labelStyle: TextStyle(
                      color: state.mediaMode == MediaMode.images && state.activeEthnic == tab.$1 ? Colors.white : textColor,
                      fontWeight: FontWeight.w700,
                    ),
                    backgroundColor: isDark ? Colors.white.withOpacity(0.06) : null,
                    disabledColor: isDark ? Colors.white.withOpacity(0.04) : Colors.grey.shade200,
                  ),
              ],
            ),
          ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: _accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.error!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedColor),
                    ),
                  ),
                  TextButton(
                    onPressed: notifier.refresh,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
          ),
          Expanded(
            child: state.isLoading && state.items.isEmpty
                ? Center(
                    child: CircularProgressIndicator(color: _accent),
                  )
                : state.items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              state.mediaMode == MediaMode.videos ? Icons.video_library_outlined : Icons.photo_library_outlined,
                              color: isDark ? Colors.white60 : Colors.grey.shade500,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.mediaMode == MediaMode.videos ? 'Chưa có video' : 'Chưa có hình ảnh',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: mutedColor),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: state.items.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          return _GalleryTile(accent: _accent, item: item);
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trang ${state.page + 1}/${state.totalPages}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: mutedColor),
                ),
                Row(
                  children: [
                    if (state.isLoadingMore) ...[
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: _accent),
                      ),
                      const SizedBox(width: 8),
                    ],
                    OutlinedButton.icon(
                      onPressed: state.canLoadMore ? notifier.loadMore : null,
                      icon: const Icon(Icons.expand_more),
                      label: const Text('Xem thêm'),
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

class _GalleryHeader extends StatelessWidget {
  const _GalleryHeader({
    required this.accent,
    required this.onReload,
    required this.isLoading,
  });
  
  final Color accent;
  final VoidCallback onReload;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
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
      child: Stack(
        children: [
          // Center content
          Column(
            children: [
              Text(
                'Thư viện hình ảnh',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hình ảnh, 360° và 3D nhà dài',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
            ],
          ),
          // Reload button (top right)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              onPressed: isLoading ? null : onReload,
              icon: AnimatedRotation(
                turns: isLoading ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: Icon(
                  Icons.refresh,
                  color: isLoading ? Colors.white38 : Colors.white,
                  size: 28,
                ),
              ),
              tooltip: 'Tải lại',
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({required this.accent, required this.item});
  final Color accent;
  final GalleryMedia item;

  @override
  Widget build(BuildContext context) {
    final previewUrl = item.displayImage;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white.withOpacity(0.9) : Colors.grey.shade800;
    final mutedColor = isDark ? Colors.white70 : Colors.grey[700];
    final surface = isDark ? const Color(0xFF2A2A2A) : Colors.white.withOpacity(0.95);
    return Material(
      color: surface,
      elevation: 10,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showMediaViewer(context),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withOpacity(0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      previewUrl.isNotEmpty
                          ? Image.network(
                              previewUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (_, __, ___) => _Placeholder(accent: accent),
                            )
                          : _Placeholder(accent: accent),
                      if (item.isVideo)
                        Container(
                          color: Colors.black.withOpacity(0.25),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(color: accent.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4)),
                                ],
                              ),
                              child: const Icon(Icons.play_arrow, color: Colors.white, size: 28),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFamily: 'serif',
                            color: textColor,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.type.isNotEmpty ? item.type : 'MEDIA',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent, fontWeight: FontWeight.bold),
                        ),
                        Icon(Icons.chevron_right, size: 18, color: isDark ? Colors.white70 : Colors.grey),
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

  void _showMediaViewer(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => _MediaViewerDialog(item: item, accent: accent),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1F2937),
      child: Center(
        child: Icon(Icons.photo, color: accent.withOpacity(0.7), size: 32),
      ),
    );
  }
}

class _MediaViewerDialog extends StatefulWidget {
  const _MediaViewerDialog({required this.item, required this.accent});
  final GalleryMedia item;
  final Color accent;

  @override
  State<_MediaViewerDialog> createState() => _MediaViewerDialogState();
}

class _MediaViewerDialogState extends State<_MediaViewerDialog> {
  VideoPlayerController? _videoController;
  Future<void>? _videoInit;

  @override
  void initState() {
    super.initState();
    _initVideoIfNeeded();
  }

  void _initVideoIfNeeded() {
    if (!widget.item.isVideo || widget.item.mediaUrl.isEmpty) return;
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.item.mediaUrl));
    _videoInit = _videoController!.initialize().then((_) {
      _videoController
        ?..setLooping(true)
        ..play();
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _toggleVideo() {
    final controller = _videoController;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Tap to close
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              color: Colors.transparent,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Close button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white, size: 32),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                // Image/Video viewer
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: _buildViewer(item),
                    ),
                  ),
                ),
                // Info
                _buildInfo(item),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewer(GalleryMedia item) {
    if (item.isVideo) {
      return _buildVideoViewer(item);
    }
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 4.0,
      child: Center(
        child: item.mediaUrl.isNotEmpty
            ? Image.network(
                item.mediaUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      color: widget.accent,
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => _MissingMedia(
                  accent: widget.accent,
                  message: 'Không thể tải ảnh',
                ),
              )
            : _MissingMedia(
                accent: widget.accent,
                message: 'Không có ảnh',
              ),
      ),
    );
  }

  Widget _buildVideoViewer(GalleryMedia item) {
    if (item.mediaUrl.isEmpty) {
      return _MissingMedia(accent: widget.accent, message: 'Không có video');
    }
    final controller = _videoController;
    return FutureBuilder(
      future: _videoInit,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done || controller == null) {
          return Center(
            child: CircularProgressIndicator(color: widget.accent),
          );
        }
        if (snapshot.hasError) {
          return _MissingMedia(accent: widget.accent, message: 'Không thể tải video');
        }
        if (!controller.value.isInitialized) {
          return _MissingMedia(accent: widget.accent, message: 'Không thể tải video');
        }
        return GestureDetector(
          onTap: _toggleVideo,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: controller.value.aspectRatio == 0 ? 16 / 9 : controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(
                  controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfo(GalleryMedia item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black.withOpacity(0.8), Colors.transparent],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (item.description != null && item.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.description!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: widget.accent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item.type.isNotEmpty ? item.type : (item.isVideo ? 'VIDEO' : 'HÌNH ẢNH'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingMedia extends StatelessWidget {
  const _MissingMedia({required this.accent, required this.message});
  final Color accent;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, color: accent, size: 48),
        const SizedBox(height: 16),
        Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    );
  }
}
