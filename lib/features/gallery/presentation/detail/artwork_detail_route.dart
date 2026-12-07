import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/artwork.dart';
import '../../data/artwork_repository_provider.dart';
import 'artwork_detail_screen.dart';

final _artworkDetailProvider = FutureProvider.autoDispose.family<Artwork?, int>(
  (ref, artworkId) =>
      ref.watch(artworkRepositoryProvider).fetchArtwork(artworkId),
  retry: (count, error) => null,
);

class ArtworkDetailRoute extends ConsumerWidget {
  const ArtworkDetailRoute({super.key, required this.artworkId});

  final int? artworkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = artworkId;
    if (id == null || id < 1) {
      return const _ArtworkStatus(message: 'Artwork not found.');
    }

    final provider = _artworkDetailProvider(id);
    return ref
        .watch(provider)
        .when(
          loading: () => const _ArtworkStatus(message: 'Loading artwork…'),
          error: (_, _) => _ArtworkStatus(
            message: 'Couldn’t load this artwork.',
            onRetry: () => ref.invalidate(provider),
          ),
          data: (artwork) => artwork == null
              ? const _ArtworkStatus(message: 'Artwork not found.')
              : ArtworkDetailScreen(artwork: artwork),
        );
  }
}

class _ArtworkStatus extends StatelessWidget {
  const _ArtworkStatus({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(liveRegion: true, child: Text(message)),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
