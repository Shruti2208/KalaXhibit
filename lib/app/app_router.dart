import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/gallery/presentation/detail/artwork_detail_route.dart';
import '../features/gallery/presentation/detail/artwork_detail_screen.dart';
import '../features/gallery/presentation/gallery_screen.dart';

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const Scaffold(body: SafeArea(child: GalleryScreen())),
        routes: [
          GoRoute(
            path: 'artwork/:id',
            name: ArtworkDetailScreen.routeName,
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              final detail = ArtworkDetailRoute(artworkId: id);
              // Mobile browsers animate history gestures themselves.
              return kIsWeb
                  ? NoTransitionPage<void>(key: state.pageKey, child: detail)
                  : MaterialPage<void>(key: state.pageKey, child: detail);
            },
          ),
        ],
      ),
    ],
  );
}
