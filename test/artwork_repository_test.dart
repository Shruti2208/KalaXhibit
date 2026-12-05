import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository.dart';

http.Response emptyPage() {
  return http.Response(
    jsonEncode({
      'info': {'total': 0},
      'data': [],
    }),
    200,
  );
}

void main() {
  test(
    'caches empty pages using the trimmed query, offset and limit',
    () async {
      var calls = 0;
      final repository = ArtworkRepository(
        MockClient((request) async {
          calls++;
          expect(request.url.queryParameters['q'], 'Monet');
          return emptyPage();
        }),
      );

      await repository.fetchPage(query: ' Monet ');
      final second = await repository.fetchPage(query: 'Monet');
      expect(second.artworks, isEmpty);
      expect(second.isStale, isFalse);
      expect(calls, 1);

      await repository.fetchPage(query: 'Monet', offset: 12);
      await repository.fetchPage(query: 'Monet', limit: 1);
      expect(calls, 3);
    },
  );

  test('rejects an all-invalid page without caching it', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response(
        jsonEncode({
          'info': {'total': 3},
          'data': [
            {'title': 'Missing ID'},
            if (calls > 1) {'id': 2, 'title': 'Valid artwork'},
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);
    final repository = ArtworkRepository(client);

    await expectLater(repository.fetchPage(), throwsFormatException);

    final page = await repository.fetchPage();
    expect(page.artworks.single.id, 2);
    expect(page.nextOffset, 2);
    expect(calls, 2);
  });

  test('uses stale data after expiry and caches the next success', () async {
    var now = DateTime.utc(2026);
    var status = 200;
    var calls = 0;
    final repository = ArtworkRepository(
      MockClient((_) async {
        calls++;
        return status == 200 ? emptyPage() : http.Response('', status);
      }),
      now: () => now,
    );

    await repository.fetchPage();
    now = now.add(const Duration(minutes: 10));
    status = 503;
    expect((await repository.fetchPage()).isStale, isTrue);
    expect(calls, 2);

    status = 200;
    expect((await repository.fetchPage(bypassCache: true)).isStale, isFalse);
    expect((await repository.fetchPage()).isStale, isFalse);
    expect(calls, 3);
  });

  test('keeps recent pages and evicts the least recently used page', () async {
    var calls = 0;
    final repository = ArtworkRepository(
      MockClient((_) async {
        calls++;
        return emptyPage();
      }),
    );

    for (var offset = 0; offset < 20; offset++) {
      await repository.fetchPage(offset: offset);
    }
    await repository.fetchPage(offset: 0);
    await repository.fetchPage(offset: 20);
    await repository.fetchPage(offset: 0);
    expect(calls, 21);

    await repository.fetchPage(offset: 1);
    expect(calls, 22);
  });

  test(
    'a 429 blocks forced requests until the 30-second cooldown has elapsed',
    () async {
      var now = DateTime.utc(2026);
      var calls = 0;
      final repository = ArtworkRepository(
        MockClient((_) async {
          calls++;
          if (calls == 1) {
            return http.Response('', 429);
          }
          return emptyPage();
        }),
        now: () => now,
      );

      final rateLimited = throwsA(
        isA<ArtworkRequestException>().having(
          (error) => error.statusCode,
          'statusCode',
          429,
        ),
      );
      await expectLater(repository.fetchPage(), rateLimited);
      await expectLater(repository.fetchPage(bypassCache: true), rateLimited);
      expect(calls, 1);

      now = now.add(const Duration(seconds: 29));
      await expectLater(repository.fetchPage(bypassCache: true), rateLimited);
      expect(calls, 1);

      now = now.add(const Duration(seconds: 1));
      await repository.fetchPage(bypassCache: true);
      expect(calls, 2);
    },
  );

  for (final invalid in ['{', '{"data":{}}']) {
    test('falls back to the matching expired page for $invalid', () async {
      var now = DateTime.utc(2026);
      var body = '{"info":{"total":1},"data":[{"id":1}]}';
      final client = MockClient((_) async => http.Response(body, 200));
      addTearDown(client.close);
      final repo = ArtworkRepository(client, now: () => now);
      await repo.fetchPage(query: 'Monet');
      now = now.add(const Duration(minutes: 11));
      body = invalid;
      final saved = await repo.fetchPage(query: 'Monet');
      expect(saved.isStale, isTrue);
      expect(saved.artworks.single.id, 1);
      await expectLater(repo.fetchPage(query: 'Hurd'), throwsFormatException);
      body = '{"info":{"total":1},"data":[{"id":2}]}';
      final fresh = await repo.fetchPage(query: 'Monet');
      expect(fresh.isStale, isFalse);
      expect(fresh.artworks.single.id, 2);
    });
  }
}
