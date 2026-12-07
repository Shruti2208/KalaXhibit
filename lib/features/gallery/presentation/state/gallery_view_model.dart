import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/artwork_page.dart';
import '../../data/artwork_repository_provider.dart';
import '../../data/artwork_type.dart';
import 'gallery_state.dart';

final galleryProvider = AsyncNotifierProvider<GalleryViewModel, GalleryState>(
  GalleryViewModel.new,
  // Surface the first failure so visitors can decide when to retry.
  retry: (retryCount, error) => null,
);

class GalleryViewModel extends AsyncNotifier<GalleryState> {
  String _lastSubmittedQuery = '';
  ArtworkType _artworkType = ArtworkType.all;
  bool _bypassCacheOnBuild = false;

  @override
  Future<GalleryState> build() async {
    final repository = ref.watch(artworkRepositoryProvider);
    final query = _lastSubmittedQuery;
    final artworkType = _artworkType;
    final bypassCache = _bypassCacheOnBuild;
    _bypassCacheOnBuild = false;
    final page = await repository.fetchPage(
      query: query,
      artworkType: artworkType,
      bypassCache: bypassCache,
    );
    return GalleryState(page: page, query: query, artworkType: artworkType);
  }

  Future<void> search(
    String query, {
    ArtworkType? artworkType,
    bool bypassCache = false,
  }) async {
    final submittedQuery = query.trim();
    final submittedType = artworkType ?? _artworkType;
    if (!state.isLoading ||
        submittedQuery != _lastSubmittedQuery ||
        submittedType != _artworkType ||
        bypassCache) {
      _lastSubmittedQuery = submittedQuery;
      _artworkType = submittedType;
      _bypassCacheOnBuild = bypassCache;
      // Rebuilding discards the previous fetch, including the initial load.
      ref.invalidateSelf(asReload: true);
    }

    try {
      await future;
    } catch (_) {
      // The provider publishes the error for the gallery's Retry control.
    }
  }

  Future<void> filterByType(ArtworkType value) {
    return search(_lastSubmittedQuery, artworkType: value);
  }

  Future<void> retry() {
    return search(_lastSubmittedQuery, bypassCache: true);
  }

  Future<void> refresh() async {
    final current = state.asData?.value;
    if (state.isLoading || current == null || current.busy) return;

    final requestRef = ref;
    final repository = requestRef.read(artworkRepositoryProvider);
    state = AsyncData(
      GalleryState(
        page: current.page,
        query: current.query,
        artworkType: current.artworkType,
        loadMoreFailed: current.loadMoreFailed,
        isRefreshing: true,
      ),
    );

    try {
      final page = await repository.fetchPage(
        query: current.query,
        artworkType: current.artworkType,
        bypassCache: true,
      );
      if (!requestRef.mounted) return;
      if (!page.isStale) {
        state = AsyncData(
          GalleryState(
            page: page,
            query: current.query,
            artworkType: current.artworkType,
          ),
        );
        return;
      }
    } catch (_) {
      if (!requestRef.mounted) return;
    }

    // A saved first page cannot replace all the pages already on screen.
    state = AsyncData(
      GalleryState(
        page: current.page.asStale(),
        query: current.query,
        artworkType: current.artworkType,
        loadMoreFailed: current.loadMoreFailed,
      ),
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (state.isLoading || current == null || current.busy) return;

    final offset = current.page.nextOffset;
    if (offset == null) return;

    final requestRef = ref;
    final repository = requestRef.read(artworkRepositoryProvider);
    state = AsyncData(
      GalleryState(
        page: current.page,
        query: current.query,
        artworkType: current.artworkType,
        loadingMore: true,
      ),
    );

    try {
      final nextPage = await repository.fetchPage(
        query: current.query,
        artworkType: current.artworkType,
        offset: offset,
        bypassCache: current.loadMoreFailed,
      );

      if (!requestRef.mounted) return;

      final combinedPage = ArtworkPage(
        artworks: [...current.page.artworks, ...nextPage.artworks],
        nextOffset: nextPage.nextOffset,
        isStale: current.page.isStale || nextPage.isStale,
      );

      state = AsyncData(
        GalleryState(
          page: combinedPage,
          query: current.query,
          artworkType: current.artworkType,
        ),
      );
    } catch (_) {
      if (!requestRef.mounted) return;

      // Keep the visible artworks and offset so Retry can request the same page.
      state = AsyncData(
        GalleryState(
          page: current.page,
          query: current.query,
          artworkType: current.artworkType,
          loadMoreFailed: true,
        ),
      );
    }
  }
}
