import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/artwork_page.dart';
import '../../data/artwork_repository_provider.dart';
import 'gallery_state.dart';

final galleryProvider = AsyncNotifierProvider<GalleryViewModel, GalleryState>(
  GalleryViewModel.new,
  // Surface the first failure so visitors can decide when to retry.
  retry: (retryCount, error) => null,
);

class GalleryViewModel extends AsyncNotifier<GalleryState> {
  String _lastSubmittedQuery = '';

  @override
  Future<GalleryState> build() async {
    final repository = ref.watch(artworkRepositoryProvider);
    _lastSubmittedQuery = '';
    final page = await repository.fetchPage();
    return GalleryState(page: page, query: '');
  }

  Future<void> search(String query, {bool bypassCache = false}) async {
    if (state.isLoading || state.asData?.value.busy == true) return;

    final submittedQuery = query.trim();
    _lastSubmittedQuery = submittedQuery;
    final repository = ref.read(artworkRepositoryProvider);

    state = const AsyncLoading<GalleryState>();

    try {
      final page = await repository.fetchPage(
        query: submittedQuery,
        bypassCache: bypassCache,
      );
      if (!ref.mounted) return;

      state = AsyncData(GalleryState(page: page, query: submittedQuery));
    } catch (error, stackTrace) {
      if (!ref.mounted) return;

      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> retry() {
    return search(_lastSubmittedQuery, bypassCache: true);
  }

  Future<void> refresh() async {
    final current = state.asData?.value;
    if (current == null || current.busy) return;

    final repository = ref.read(artworkRepositoryProvider);
    state = AsyncData(
      GalleryState(
        page: current.page,
        query: current.query,
        loadMoreFailed: current.loadMoreFailed,
        isRefreshing: true,
      ),
    );

    try {
      final page = await repository.fetchPage(
        query: current.query,
        bypassCache: true,
      );
      if (!ref.mounted) return;
      if (!page.isStale) {
        state = AsyncData(GalleryState(page: page, query: current.query));
        return;
      }
    } catch (_) {
      if (!ref.mounted) return;
    }

    // A saved first page cannot replace all the pages already on screen.
    state = AsyncData(
      GalleryState(
        page: current.page.asStale(),
        query: current.query,
        loadMoreFailed: current.loadMoreFailed,
      ),
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || current.busy) return;

    final offset = current.page.nextOffset;
    if (offset == null) return;

    final repository = ref.read(artworkRepositoryProvider);
    state = AsyncData(
      GalleryState(page: current.page, query: current.query, loadingMore: true),
    );

    try {
      final nextPage = await repository.fetchPage(
        query: current.query,
        offset: offset,
        bypassCache: current.loadMoreFailed,
      );

      if (!ref.mounted) return;

      final combinedPage = ArtworkPage(
        artworks: [...current.page.artworks, ...nextPage.artworks],
        nextOffset: nextPage.nextOffset,
        isStale: current.page.isStale || nextPage.isStale,
      );

      state = AsyncData(GalleryState(page: combinedPage, query: current.query));
    } catch (_) {
      if (!ref.mounted) return;

      // Keep the visible artworks and offset so Retry can request the same page.
      state = AsyncData(
        GalleryState(
          page: current.page,
          query: current.query,
          loadMoreFailed: true,
        ),
      );
    }
  }
}
