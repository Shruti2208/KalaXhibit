import 'dart:math' as math;

import 'package:kalaxhibit/features/gallery/presentation/state/gallery_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/app_theme.dart';
import '../data/artwork_repository.dart';
import 'collection/collection_section.dart';
import 'collection/empty_collection.dart';
import 'connectivity/browser_online_provider.dart';
import 'footer/gallery_footer.dart';
import 'hero/gallery_intro.dart';
import 'connectivity/saved_results_banner.dart';
import 'hero/gallery_hero.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  final _collectionKey = GlobalKey();

  void _showCollection() {
    final collection = _collectionKey.currentContext;
    if (collection == null) return;

    Scrollable.ensureVisible(
      collection,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final gallery = ref.watch(galleryProvider);
    final isOffline = ref.watch(browserOnlineProvider).asData?.value == false;
    final galleryState = gallery.asData?.value;
    final artworks = galleryState?.page.artworks;
    final showSpotlight =
        galleryState?.isBrowsing == true &&
        artworks != null &&
        artworks.any((artwork) => artwork.imageUri != null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final intro = GalleryIntro(
          searchLocked: gallery.isLoading || galleryState?.busy == true,
          onSearch: (query) => ref.read(galleryProvider.notifier).search(query),
          onExplore: _showCollection,
        );
        final sidePadding = math.max(
          AppTheme.minimumGutter,
          (constraints.maxWidth - AppTheme.maximumContentWidth) / 2,
        );
        final contentWidth = math.max(
          0.0,
          constraints.maxWidth - 2 * sidePadding,
        );

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(sidePadding, 24, sidePadding, 0),
                child: GalleryHero(
                  intro: intro,
                  spotlightArtworks: showSpotlight ? artworks : null,
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(key: _collectionKey)),
            if (galleryState != null &&
                (isOffline || galleryState.page.isStale))
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(sidePadding, 16, sidePadding, 0),
                  child: SavedResultsBanner(
                    isOffline: isOffline,
                    isRefreshing: galleryState.isRefreshing,
                    onRefresh: galleryState.busy
                        ? null
                        : () => ref.read(galleryProvider.notifier).refresh(),
                  ),
                ),
              ),
            gallery.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.heroTerracotta,
                    backgroundColor: AppTheme.heroSand,
                  ),
                ),
              ),
              error: (error, stackTrace) => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isOffline
                            ? 'You’re offline. Reconnect to load the collection.'
                            : error is ArtworkRequestException &&
                                  error.statusCode == 429
                            ? 'The collection is busy. Please try again shortly.'
                            : 'Couldn’t load the collection.',
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(galleryProvider.notifier).retry(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (state) {
                if (state.page.artworks.isEmpty &&
                    state.page.nextOffset == null) {
                  return SliverLayoutBuilder(
                    builder: (context, sliverConstraints) {
                      const topPadding = 24.0;
                      final availableHeight =
                          sliverConstraints.viewportMainAxisExtent -
                          sliverConstraints.precedingScrollExtent -
                          topPadding;
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            sidePadding,
                            topPadding,
                            sidePadding,
                            0,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: math.max(0, availableHeight),
                            ),
                            child: EmptyCollection(
                              compact: contentWidth < 440,
                              isSearching: !state.isBrowsing,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }

                return CollectionSection(
                  galleryState: state,
                  width: contentWidth,
                  sidePadding: sidePadding,
                  onLoadMore: () =>
                      ref.read(galleryProvider.notifier).loadMore(),
                );
              },
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: GalleryFooter(sidePadding: sidePadding),
              ),
            ),
          ],
        );
      },
    );
  }
}
