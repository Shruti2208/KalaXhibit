import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kalaxhibit/features/gallery/data/artwork.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository_provider.dart';
import 'package:kalaxhibit/features/gallery/presentation/collection/artwork_card.dart';
import 'package:kalaxhibit/features/gallery/presentation/detail/artwork_detail_screen.dart';
import 'package:kalaxhibit/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('opens an artwork from search and returns to the same results', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final queries = <String?>[];
    final types = <String?>[];
    final earlierSearch = Completer<http.Response>();
    final client = MockClient((request) async {
      final query = request.url.queryParameters['q'];
      queries.add(query);
      types.add(request.url.queryParameters['type']);
      if (query == 'landscape') return earlierSearch.future;
      return http.Response(
        jsonEncode({
          'info': {'total': 1},
          'data': [
            if (query == 'Monet')
              {
                'id': 2,
                'title': 'Water Lilies',
                'technique': 'Oil on canvas',
                'description':
                    '<em>Water Lilies</em> depicts the pond at Giverny.',
              }
            else
              {'id': 1, 'title': 'Another artwork'},
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artworkRepositoryProvider.overrideWithValue(
            ArtworkRepository(client),
          ),
        ],
        child: const KalaXhibitApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'landscape');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pump();
    expect(find.text('Searching…'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Monet');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    earlierSearch.complete(http.Response('', 503));
    await tester.pumpAndSettle();
    expect(queries, [null, 'landscape', 'Monet']);

    final paintings = find.widgetWithText(ChoiceChip, 'Paintings');
    await tester.tap(paintings);
    await tester.pumpAndSettle();
    expect(queries.last, 'Monet');
    expect(types, [null, null, null, 'Painting']);
    expect(tester.widget<ChoiceChip>(paintings).selected, isTrue);

    final card = find.byType(ArtworkCard);
    final galleryScroll = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    expect(
      tester.state<ScrollableState>(galleryScroll).position.pixels,
      greaterThan(0),
    );
    await tester.scrollUntilVisible(card, 180, scrollable: galleryScroll);
    await tester.pumpAndSettle();
    final cardPosition = tester.getTopLeft(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    final detail = find.byType(ArtworkDetailScreen);
    expect(detail, findsOneWidget);
    expect(find.text('Water Lilies'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Oil on canvas'), findsOneWidget);
    final description = tester.widget<Text>(
      find.text('Water Lilies depicts the pond at Giverny.'),
    );
    final titleInDescription = (description.textSpan! as TextSpan).children!
        .whereType<TextSpan>()
        .singleWhere((span) => span.text == 'Water Lilies');
    expect(titleInDescription.style?.fontStyle, FontStyle.italic);
    expect(find.text('Image unavailable'), findsOneWidget);

    await tester.tap(find.text('Back to gallery'));
    await tester.pumpAndSettle();

    expect(detail, findsNothing);
    expect(find.text('Water Lilies'), findsOneWidget);
    expect(tester.getTopLeft(card), cardPosition);
    expect(queries, [null, 'landscape', 'Monet', 'Monet']);
    expect(tester.widget<ChoiceChip>(paintings).selected, isTrue);
  });

  testWidgets('artwork details remain readable on a narrow screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const title = 'A long catalogue title for an artwork from the collection';
    const description = 'A view of the garden pond at Giverny.';

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(1.6)),
          child: child!,
        ),
        home: const ArtworkDetailScreen(
          artwork: Artwork(id: 2, title: title, description: description),
        ),
      ),
    );

    final artworkTitle = find.text(title);
    final notes = find.text(description);
    expect(
      tester.getTopLeft(artworkTitle).dy,
      lessThan(tester.getTopLeft(notes).dy),
    );
    await tester.ensureVisible(notes);
    expect(notes.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening an artwork URL loads its catalogue record', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/artwork/42';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final paths = <String>[];
    final client = MockClient((request) async {
      paths.add(request.url.path);
      if (request.url.path.endsWith('/42')) {
        expect(request.url.queryParameters['indent'], '0');
      }
      return http.Response(
        jsonEncode(
          request.url.path.endsWith('/42')
              ? {
                  'data': {
                    'id': 42,
                    'title': 'Shared painting',
                    'description': 'A catalogue note retrieved by ID.',
                    'share_license_status': 'CC0',
                  },
                }
              : {
                  'info': {'total': 0},
                  'data': [],
                },
        ),
        200,
      );
    });
    addTearDown(client.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artworkRepositoryProvider.overrideWithValue(
            ArtworkRepository(client),
          ),
        ],
        child: const KalaXhibitApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(paths, contains('/api/artworks/42'));
    expect(find.text('Shared painting'), findsOneWidget);
    expect(find.text('A catalogue note retrieved by ID.'), findsOneWidget);

    await tester.tap(find.text('Back to gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(ArtworkDetailScreen), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Search'), findsOneWidget);
  });
}
