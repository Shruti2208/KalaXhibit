import 'artwork.dart';

class ArtworkPage {
  ArtworkPage({
    required Iterable<Artwork> artworks,
    required this.nextOffset,
    this.isStale = false,
  }) : artworks = List.unmodifiable(artworks);

  final List<Artwork> artworks;
  final int? nextOffset;
  final bool isStale;

  ArtworkPage asStale() {
    return ArtworkPage(
      artworks: artworks,
      nextOffset: nextOffset,
      isStale: true,
    );
  }

  factory ArtworkPage.fromJson(Object? json, {required int offset}) {
    // Reject malformed responses before they reach the cache or gallery.
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Expected a Cleveland artwork page.');
    }

    final data = json['data'];
    final info = json['info'];
    final total = info is Map ? info['total'] : null;
    if (data is! List || total is! int || total < 0) {
      throw const FormatException('Invalid Cleveland artwork page metadata.');
    }

    final artworks = data.map(Artwork.fromJson).whereType<Artwork>().toList();
    // An empty response is valid. A page with only malformed records failed.
    if (data.isNotEmpty && artworks.isEmpty) {
      throw const FormatException(
        'Cleveland returned no valid artwork records.',
      );
    }

    // Count all server rows, including records that could not be parsed.
    final followingOffset = offset + data.length;
    return ArtworkPage(
      artworks: artworks,
      nextOffset: data.isNotEmpty && followingOffset < total
          ? followingOffset
          : null,
    );
  }
}
