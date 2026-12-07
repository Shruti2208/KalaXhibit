import '../../data/artwork_page.dart';
import '../../data/artwork_type.dart';

class GalleryState {
  const GalleryState({
    required this.page,
    required this.query,
    this.artworkType = ArtworkType.all,
    this.loadingMore = false,
    this.isRefreshing = false,
    this.loadMoreFailed = false,
  });

  final ArtworkPage page;
  final String query;
  final ArtworkType artworkType;
  final bool loadingMore;
  final bool isRefreshing;
  final bool loadMoreFailed;

  bool get isBrowsing => query.isEmpty && artworkType == ArtworkType.all;
  bool get busy => loadingMore || isRefreshing;
}
