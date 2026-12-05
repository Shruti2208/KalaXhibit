import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../state/gallery_state.dart';
import 'masonry_artwork_grid.dart';

class CollectionSection extends StatelessWidget {
  const CollectionSection({
    super.key,
    required this.galleryState,
    required this.width,
    required this.sidePadding,
    required this.onLoadMore,
  });

  final GalleryState galleryState;
  final double width;
  final double sidePadding;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final page = galleryState.page;
    final hasMore = page.nextOffset != null;
    var columns = 1;
    if (width >= 1280) {
      columns = 4;
    } else if (width >= 960) {
      columns = 3;
    } else if (width >= 640) {
      columns = 2;
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(sidePadding, 26, sidePadding, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    galleryState.isBrowsing
                        ? 'Explore the collection'
                        : 'Results for “${galleryState.query}”',
                    style: AppTheme.collectionHeading,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  galleryState.isBrowsing
                      ? 'Cleveland Museum of Art'
                      : 'The museum searches titles, artists, and other catalogue '
                            'text, including descriptions and inscriptions.',
                  style: AppTheme.heroBody,
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: sidePadding, vertical: 24),
          sliver: MasonryArtworkGrid(artworks: page.artworks, columns: columns),
        ),
        if (hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(sidePadding, 0, sidePadding, 24),
              child: _PaginationFooter(
                loading: galleryState.loadingMore,
                failed: galleryState.loadMoreFailed,
                onLoadMore: galleryState.isRefreshing ? null : onLoadMore,
              ),
            ),
          ),
      ],
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.loading,
    required this.failed,
    required this.onLoadMore,
  });

  final bool loading;
  final bool failed;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppTheme.heroTerracotta,
          backgroundColor: AppTheme.heroSand,
        ),
      );
    }

    return Column(
      children: [
        if (failed) ...[
          const Text('Couldn’t load more artworks.'),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: onLoadMore,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.heroSoftIvory,
            side: const BorderSide(color: AppTheme.heroTerracotta),
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            textStyle: AppTheme.heroControl,
          ),
          icon: Icon(failed ? Icons.refresh : Icons.expand_more),
          label: Text(failed ? 'Retry' : 'Load more'),
        ),
      ],
    );
  }
}
