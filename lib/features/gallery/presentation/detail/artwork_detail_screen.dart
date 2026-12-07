import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../data/artwork.dart';
import '../shared/artwork_image.dart';

class ArtworkDetailScreen extends StatelessWidget {
  const ArtworkDetailScreen({super.key, required this.artwork});

  final Artwork artwork;

  static const routeName = 'artwork';

  static void open(BuildContext context, Artwork artwork) {
    context.goNamed(routeName, pathParameters: {'id': artwork.id.toString()});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.heroPanel, AppTheme.heroIndigo, AppTheme.ink],
            stops: [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 960;
              final gutter = (constraints.maxWidth * 0.045)
                  .clamp(20.0, 64.0)
                  .toDouble();
              final heading = _ArtworkHeading(
                artwork: artwork,
                titleSize: wide
                    ? (constraints.maxWidth * 0.044)
                          .clamp(44.0, 60.0)
                          .toDouble()
                    : (constraints.maxWidth * 0.10)
                          .clamp(34.0, 46.0)
                          .toDouble(),
              );
              final stage = _ArtworkStage(artwork: artwork);
              final notes = _ArtworkNotes(artwork: artwork);

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(gutter, 18, gutter, 56),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            autofocus: true,
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.heroGold,
                              minimumSize: const Size(0, 48),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            icon: const BackButtonIcon(),
                            label: const Text('Back to gallery'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(
                          height: 1,
                          color: AppTheme.heroPanelBorder,
                        ),
                        SizedBox(height: wide ? 40 : 24),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 48,
                            children: [
                              Expanded(flex: 3, child: stage),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 28,
                                  children: [heading, notes],
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 24,
                            children: [heading, stage, notes],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ArtworkHeading extends StatelessWidget {
  const _ArtworkHeading({required this.artwork, required this.titleSize});

  final Artwork artwork;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final artist = artwork.creatorCredit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        const Text(
          'CLEVELAND MUSEUM OF ART',
          style: TextStyle(
            color: AppTheme.heroGold,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.8,
          ),
        ),
        Semantics(
          header: true,
          namesRoute: true,
          child: Text(
            artwork.title,
            style: AppTheme.heroTitle.copyWith(
              color: AppTheme.heroIvory,
              fontSize: titleSize,
              letterSpacing: -0.7,
              height: 1.06,
            ),
          ),
        ),
        if (artist != null)
          Text(
            artist,
            style: const TextStyle(
              color: AppTheme.heroSand,
              fontFamily: 'Lora',
              fontSize: 19,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
      ],
    );
  }
}

class _ArtworkStage extends StatelessWidget {
  const _ArtworkStage({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final imageUri = artwork.imageUri;
    const placeholder = ColoredBox(
      color: AppTheme.ink,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  color: AppTheme.heroSand,
                ),
                Text(
                  'Image unavailable',
                  style: TextStyle(color: AppTheme.heroSand),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 720),
        child: AspectRatio(
          aspectRatio: artwork.imageAspectRatio ?? 1.4,
          child: DecoratedBox(
            decoration: BoxDecoration(boxShadow: [AppTheme.frameShadow]),
            child: imageUri == null
                ? placeholder
                : ArtworkImage(
                    uri: imageUri,
                    placeholder: placeholder,
                    excludeFromSemantics: true,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ArtworkNotes extends StatelessWidget {
  const _ArtworkNotes({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final description = artwork.description;
    final metadata = <String, String>{
      'Date': ?artwork.dateLabel,
      'Medium': ?artwork.technique,
      'Credit': ?artwork.creditLine,
    };

    if (description == null && metadata.isEmpty) {
      return const SizedBox.shrink();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (description != null)
            ColoredBox(
              color: AppTheme.heroPanel,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'About this artwork',
                        style: TextStyle(
                          color: AppTheme.heroSand,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    Text.rich(
                      _museumDescription(description),
                      style: const TextStyle(
                        color: AppTheme.heroIvory,
                        fontFamily: 'Lora',
                        fontSize: 17,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (metadata.isNotEmpty)
            ColoredBox(
              color: AppTheme.deepClay,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                child: Wrap(
                  spacing: 28,
                  runSpacing: 14,
                  children: [
                    for (final entry in metadata.entries)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            entry.key,
                            style: const TextStyle(
                              color: AppTheme.heroIvory,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                          Text(
                            entry.value,
                            style: const TextStyle(
                              color: AppTheme.heroIvory,
                              fontSize: 15,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final _museumEmphasis = RegExp(
  r'<(em|i)\s*>(.*?)</\1\s*>',
  caseSensitive: false,
  dotAll: true,
);

TextSpan _museumDescription(String description) {
  final spans = <TextSpan>[];
  var cursor = 0;
  for (final match in _museumEmphasis.allMatches(description)) {
    spans.add(TextSpan(text: description.substring(cursor, match.start)));
    spans.add(
      TextSpan(
        text: match.group(2),
        style: const TextStyle(fontStyle: FontStyle.italic),
      ),
    );
    cursor = match.end;
  }
  spans.add(TextSpan(text: description.substring(cursor)));
  return TextSpan(children: spans);
}
