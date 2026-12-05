import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/artwork.dart';
import 'artwork_card.dart';

class MasonryArtworkGrid extends StatelessWidget {
  const MasonryArtworkGrid({
    super.key,
    required this.artworks,
    required this.columns,
  });

  final List<Artwork> artworks;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return SliverMasonryGrid.count(
      crossAxisCount: columns,
      mainAxisSpacing: 20,
      crossAxisSpacing: 24,
      childCount: artworks.length,
      itemBuilder: (context, index) {
        final artwork = artworks[index];
        return ArtworkCard(key: ValueKey(artwork.id), artwork: artwork);
      },
    );
  }
}
