import '../../data/artwork_page.dart';

class GalleryState {
  const GalleryState({
    required this.page,
    required this.query,
    this.loadingMore = false,
    this.isRefreshing = false,
    this.loadMoreFailed = false,
  });

  final ArtworkPage page;
  final String query;
  final bool loadingMore;
  final bool isRefreshing;
  final bool loadMoreFailed;

  bool get isBrowsing => query.isEmpty;
  bool get busy => loadingMore || isRefreshing;
}
