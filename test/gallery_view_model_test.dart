import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository_provider.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_type.dart';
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

  test(
    'latest search replaces an earlier search and the initial load',
    () async {
      final initial = Completer<http.Response>();
      final earlier = Completer<http.Response>();
      final latest = Completer<http.Response>();
      final client = MockClient((request) {
        return switch (request.url.queryParameters['q']) {
          'Monet' => earlier.future,
          'Hurd' => latest.future,
          _ => initial.future,
        };
      });
      addTearDown(client.close);
      final container = ProviderContainer.test(
        overrides: [
          artworkRepositoryProvider.overrideWithValue(
            ArtworkRepository(client),
          ),
        ],
      );
      final queries = <String>[];
      container.listen(galleryProvider, (_, next) {
        if (next.asData case final data?) queries.add(data.value.query);
      });
      final initialLoad = container.read(galleryProvider.future);
      final vm = container.read(galleryProvider.notifier);
      final firstSearch = vm.search('Monet');
      final secondSearch = vm.search(' Hurd ');

      latest.complete(_artworkResponse(3));
      await secondSearch;
      expect((await initialLoad).query, 'Hurd');
      earlier.complete(_artworkResponse(2));
      initial.complete(http.Response('', 503));
      await firstSearch;
      await container.pump();

      final state = container.read(galleryProvider).requireValue;
      expect(state.query, 'Hurd');
      expect(state.page.artworks.single.id, 3);
      expect(queries, ['Hurd']);
    },
  );

  for (final action in ['pagination', 'refresh']) {
    test('a pending $action request cannot overwrite a search', () async {
      final pending = Completer<http.Response>();
      var browsingRequests = 0;
      final client = MockClient((request) async {
        if (request.url.queryParameters['q'] == 'Monet') {
          return _artworkResponse(3);
        }
        if (browsingRequests++ == 0) return _artworkResponse(1, total: 2);
        return pending.future;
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
      final previousRequest = action == 'pagination'
          ? vm.loadMore()
          : vm.refresh();

      await vm.search('Monet');
      pending.complete(_artworkResponse(2));
      await previousRequest;

      final state = container.read(galleryProvider).requireValue;
      expect(state.query, 'Monet');
      expect(state.page.artworks.single.id, 3);
    });
  }

  test(
    'artwork type follows the query through retries and pagination',
    () async {
      final requests = <(String?, String?, String?)>[];
      final client = MockClient((request) async {
        final parameters = request.url.queryParameters;
        final type = parameters['type'];
        final offset = parameters['skip'];
        requests.add((parameters['q'], type, offset));
        if (type == null) return _artworkResponse(1);
        if (requests.length == 3) return http.Response('', 503);
        return _artworkResponse(offset == '0' ? 2 : 3, total: 2);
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
      await vm.search('landscape');
      await vm.filterByType(ArtworkType.painting);
      expect(container.read(galleryProvider).hasError, isTrue);

      await vm.retry();
      await vm.loadMore();
      GalleryState state() => container.read(galleryProvider).requireValue;
      expect(state().query, 'landscape');
      expect(state().artworkType, ArtworkType.painting);
      expect(state().page.artworks.map((artwork) => artwork.id), [2, 3]);

      await vm.refresh();
      expect(state().page.artworks.single.id, 2);
      await vm.filterByType(ArtworkType.all);
      expect(state().query, 'landscape');
      expect(state().artworkType, ArtworkType.all);
      expect(state().page.artworks.single.id, 1);
      expect(requests, [
        (null, null, '0'),
        ('landscape', null, '0'),
        ('landscape', 'Painting', '0'),
        ('landscape', 'Painting', '0'),
        ('landscape', 'Painting', '1'),
        ('landscape', 'Painting', '0'),
      ]);
    },
  );
}

http.Response _artworkResponse(int id, {int total = 1}) {
  return http.Response(
    jsonEncode({
      'info': {'total': total},
      'data': [
        {'id': id, 'title': 'Artwork $id'},
      ],
    }),
    200,
  );
}
