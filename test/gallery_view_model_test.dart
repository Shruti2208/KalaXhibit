import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository_provider.dart';
import 'package:kalaxhibit/features/gallery/presentation/state/gallery_state.dart';
import 'package:kalaxhibit/features/gallery/presentation/state/gallery_view_model.dart';

void main() {
  test(
    'failed pagination keeps the cards and retries the same offset',
    () async {
      final offsets = <String?>[];
      final client = MockClient((request) async {
        final offset = request.url.queryParameters['skip'];
        offsets.add(offset);
        if (offsets.length == 2) return http.Response('', 503);

        final id = offset == '0' ? 1 : 2;
        return http.Response(
          jsonEncode({
            'info': {'total': 2},
            'data': [
              {'id': id, 'title': 'Artwork $id'},
            ],
          }),
          200,
        );
      });
      addTearDown(client.close);
      final container = ProviderContainer.test(
        overrides: [
          artworkRepositoryProvider.overrideWithValue(
            ArtworkRepository(client),
          ),
        ],
      );

      await container.read(galleryProvider.future);
      final viewModel = container.read(galleryProvider.notifier);
      await viewModel.loadMore();

      final failed = container.read(galleryProvider).requireValue;
      expect(failed.loadMoreFailed, isTrue);
      expect(failed.page.artworks.map((artwork) => artwork.id), [1]);

      await viewModel.loadMore();
      final retried = container.read(galleryProvider).requireValue;
      expect(retried.loadMoreFailed, isFalse);
      expect(retried.page.artworks.map((artwork) => artwork.id), [1, 2]);
      expect(offsets, ['0', '1', '1']);
    },
  );

  test(
    'refresh preserves loaded pages until a fresh first page arrives',
    () async {
      final pending = Completer<http.Response>();
      final offsets = <String?>[];
      final client = MockClient((request) async {
        offsets.add(request.url.queryParameters['skip']);
        if (offsets.length == 3) return pending.future;
        if (offsets.length == 4) return http.Response('', 400);
        return http.Response(
          jsonEncode({
            'info': {'total': 5},
            'data': [
              {'id': offsets.length},
            ],
          }),
          200,
        );
      });
      addTearDown(client.close);
      final container = ProviderContainer.test(
        overrides: [
          artworkRepositoryProvider.overrideWithValue(
            ArtworkRepository(client),
          ),
        ],
      );
      await container.read(galleryProvider.future);
      final vm = container.read(galleryProvider.notifier);
      await vm.loadMore();
      final refresh = vm.refresh();
      GalleryState state() => container.read(galleryProvider).requireValue;
      expect(state().isRefreshing, isTrue);
      expect(state().page.artworks.map((a) => a.id), [1, 2]);
      await vm.refresh();
      await vm.search('ignored');
      await vm.loadMore();
      pending.complete(http.Response('', 503));
      await refresh;
      for (var attempt = 0; attempt < 2; attempt++) {
        if (attempt == 1) await vm.refresh();
        expect(state().page.artworks.map((a) => a.id), [1, 2]);
        expect(state().page.nextOffset, 2);
        expect(state().page.isStale, isTrue);
        expect(state().isRefreshing, isFalse);
      }
      await vm.refresh();
      expect(state().page.isStale, isFalse);
      expect(state().page.artworks.single.id, 5);
      expect(state().page.nextOffset, 1);
      expect(offsets, ['0', '1', '0', '0', '0']);
    },
  );
}
