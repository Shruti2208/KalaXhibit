@TestOn('browser')
library;

import 'dart:async';
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kalaxhibit/features/gallery/data/api_config.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository.dart';
import 'package:kalaxhibit/features/gallery/data/artwork_repository_provider.dart';
import 'package:kalaxhibit/features/gallery/presentation/collection/artwork_card.dart';
import 'package:kalaxhibit/features/gallery/presentation/connectivity/browser_online_provider.dart';
import 'package:kalaxhibit/features/gallery/presentation/shared/artwork_image.dart';
import 'package:kalaxhibit/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.defaultRouteNameTestValue = '/';
  });
  tearDown(() {
    binding.platformDispatcher.clearDefaultRouteNameTestValue();
  });

  testWidgets('a slow collection request times out and can be retried', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    var requests = 0;
    final client = MockClient((_) async {
      if (requests++ == 0) return pending.future;
      return _artworkResponse;
    });
    addTearDown(client.close);
    await _pumpGallery(tester, client);
    await tester.pump(ApiConfig.requestTimeout);
    await tester.pumpAndSettle();
    expect(
      find.text('The collection took too long to respond. Try again.'),
      findsOneWidget,
    );

    final retry = find.widgetWithText(TextButton, 'Retry');
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(requests, 2);
    await _revealPainting(tester);
    pending.complete(http.Response('', 503));
    await tester.pumpAndSettle();
    expect(find.text('Browser test painting'), findsOneWidget);
  });

  testWidgets('losing connectivity announces that loaded artworks are saved', (
    tester,
  ) async {
    final connectivity = StreamController<bool>();
    final client = MockClient((_) async => _artworkResponse);
    addTearDown(connectivity.close);
    addTearDown(client.close);
    await _pumpGallery(tester, client, connectivity: connectivity.stream);
    connectivity.add(true);
    await tester.pumpAndSettle();
    await _revealPainting(tester);

    connectivity.add(false);
    await tester.pumpAndSettle();
    expect(find.text('You’re offline'), findsOneWidget);
    expect(find.text('Showing previously loaded artworks.'), findsOneWidget);
    await _revealPainting(tester);

    connectivity.add(true);
    await tester.pumpAndSettle();
    expect(find.text('You’re offline'), findsNothing);
  });

  testWidgets(
    'collapsing an artwork box does not lay out an HTML image at zero size',
    (tester) async {
      final uri = Uri.dataFromString(
        '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"></svg>',
        mimeType: 'image/svg+xml',
      );
      final size = ValueNotifier<double>(100);
      final client = MockClient((_) async => _artworkResponse);
      addTearDown(client.close);
      addTearDown(size.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            artworkRepositoryProvider.overrideWithValue(
              ArtworkRepository(client),
            ),
          ],
          child: MaterialApp(
            home: Center(
              child: ValueListenableBuilder<double>(
                valueListenable: size,
                builder: (context, dimension, child) =>
                    SizedBox.square(dimension: dimension, child: child),
                child: ArtworkImage(
                  uri: uri,
                  placeholder: const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(Image), findsOneWidget);

      size.value = 0;
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'keyboard navigation keeps the selected filter and restores artwork focus',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final client = MockClient((_) async => _artworkResponse);
        addTearDown(client.close);
        await _pumpGallery(tester, client);
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'painting');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          'Collection results',
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final paintings = find.widgetWithText(ChoiceChip, 'Paintings');
        expect(
          tester
              .getSemantics(paintings)
              .getSemanticsData()
              .flagsCollection
              .isFocused,
          Tristate.isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(
          tester
              .getSemantics(paintings)
              .getSemanticsData()
              .flagsCollection
              .isChecked,
          CheckedState.isTrue,
        );

        for (var step = 0; step < 5; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        final artworkFocus = FocusManager.instance.primaryFocus;
        final card = find.byType(ArtworkCard);
        expect(
          tester.getSemantics(card).label,
          contains('Browser test painting'),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Back to gallery'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Back to gallery'), findsNothing);
        expect(tester.widget<ChoiceChip>(paintings).selected, isTrue);
        expect(FocusManager.instance.primaryFocus, same(artworkFocus));
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'browser history returns to the gallery without a second animation',
    (tester) async {
      final client = MockClient((_) async => _artworkResponse);
      addTearDown(client.close);
      await _pumpGallery(tester, client);
      await tester.pumpAndSettle();
      await _revealPainting(tester);
      final card = find.byType(ArtworkCard);
      final cardPosition = tester.getTopLeft(card);
      await tester.tap(card);
      await tester.pumpAndSettle();

      final backButton = find.text('Back to gallery');
      final detail = tester.element(backButton);
      final route = ModalRoute.of(detail)!;
      expect(route.transitionDuration, Duration.zero);
      expect(route.reverseTransitionDuration, Duration.zero);

      final history = GoRouter.of(detail).routeInformationProvider;
      await history.didPushRouteInformation(
        RouteInformation(uri: Uri(path: '/')),
      );
      await tester.pumpAndSettle();
      expect(backButton, findsNothing);
      expect(card, findsOneWidget);
      expect(tester.getTopLeft(card), cardPosition);

      await history.didPushRouteInformation(
        RouteInformation(uri: Uri(path: '/artwork/42')),
      );
      await tester.pumpAndSettle();
      expect(backButton, findsOneWidget);
    },
  );
}

Future<void> _revealPainting(WidgetTester tester) async {
  final painting = find.text('Browser test painting');
  await tester.scrollUntilVisible(
    painting,
    180,
    scrollable: find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    ),
  );
  await tester.pumpAndSettle();
  expect(painting, findsOneWidget);
}

Future<void> _pumpGallery(
  WidgetTester tester,
  http.Client client, {
  Stream<bool>? connectivity,
}) async {
  await tester.binding.setSurfaceSize(const Size(1280, 960));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        artworkRepositoryProvider.overrideWithValue(ArtworkRepository(client)),
        if (connectivity != null)
          browserOnlineProvider.overrideWith((ref) => connectivity),
      ],
      child: const KalaXhibitApp(),
    ),
  );
}

http.Response get _artworkResponse => http.Response(
  '{"info":{"total":1},"data":[{"id":42,"title":"Browser test painting"}]}',
  200,
);
