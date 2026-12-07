import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../data/artwork.dart';
import '../detail/artwork_detail_screen.dart';
import '../shared/artwork_image.dart';

class SpotlightSlot extends StatefulWidget {
  const SpotlightSlot({super.key, required this.artworks, this.width});

  final List<Artwork>? artworks;
  final double? width;

  @override
  State<SpotlightSlot> createState() => _SpotlightSlotState();
}

class _SpotlightSlotState extends State<SpotlightSlot> {
  late List<Artwork>? _lastBrowseArtworks = widget.artworks;

  @override
  void didUpdateWidget(covariant SpotlightSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.artworks != null) {
      _lastBrowseArtworks = widget.artworks;
    }
  }

  @override
  Widget build(BuildContext context) {
    final artworks = _lastBrowseArtworks;
    if (artworks == null) return const SizedBox.shrink();

    // Keep the same layout and slide while search hides the spotlight.
    final visible = widget.artworks != null;
    return SizedBox(
      width: widget.width,
      child: ExcludeFocus(
        excluding: !visible,
        child: IgnorePointer(
          ignoring: !visible,
          child: ExcludeSemantics(
            excluding: !visible,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: SpotlightSection(artworks: artworks),
            ),
          ),
        ),
      ),
    );
  }
}

class SpotlightSection extends StatefulWidget {
  const SpotlightSection({super.key, required this.artworks});

  final List<Artwork> artworks;

  @override
  State<SpotlightSection> createState() => _SpotlightSectionState();
}

class _SpotlightSectionState extends State<SpotlightSection> {
  late final List<Artwork> _slides;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final candidates = widget.artworks
        .where((artwork) => artwork.imageUri != null)
        .toList();
    candidates.shuffle();
    _slides = candidates.take(3).toList();
  }

  void _move(int step) {
    setState(() {
      _currentIndex = (_currentIndex + step) % _slides.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_slides.isEmpty) return const SizedBox.shrink();

    final artwork = _slides[_currentIndex];
    final credit = artwork.creatorCredit;
    final date = artwork.dateLabel;
    final credits = [?credit, ?date];
    final textScale = MediaQuery.textScalerOf(context);
    final details = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight:
            2 * textScale.scale(22) * 1.3 + 2 * textScale.scale(15) * 1.3 + 6,
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              artwork.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.spotlightTitle.copyWith(height: 1.3),
            ),
            if (credits.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                credits.join(' · '),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.spotlightLabel.copyWith(height: 1.3),
              ),
            ],
          ],
        ),
      ),
    );

    final image = AspectRatio(
      aspectRatio: 1.65,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const frameWidth = 2.0;
          final fitted = applyBoxFit(
            BoxFit.contain,
            Size(artwork.imageAspectRatio ?? 1.65, 1),
            Size(
              constraints.maxWidth - 2 * frameWidth,
              constraints.maxHeight - 2 * frameWidth,
            ),
          ).destination;
          if (fitted.isEmpty) return const SizedBox.shrink();

          return AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: Center(
              key: ValueKey(artwork.id),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.heroGold,
                    width: frameWidth,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(frameWidth),
                  child: SizedBox(
                    width: fitted.width,
                    height: fitted.height,
                    child: ArtworkImage(
                      uri: artwork.imageUri!,
                      excludeFromSemantics: true,
                      placeholder: const Center(
                        child: Text(
                          'Image unavailable',
                          textAlign: TextAlign.center,
                          style: AppTheme.spotlightBody,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    final artworkArea = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: const Text(
            'Collection Spotlight',
            textAlign: TextAlign.center,
            style: AppTheme.spotlightHeading,
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: Colors.transparent,
          child: Semantics(
            button: true,
            child: InkWell(
              focusColor: AppTheme.heroGold.withAlpha(90),
              onTap: () => ArtworkDetailScreen.open(context, artwork),
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 660),
                    child: image,
                  ),
                  const SizedBox(height: 14),
                  details,
                  const Text('View artwork', style: AppTheme.spotlightLabel),
                ],
              ),
            ),
          ),
        ),
        if (_slides.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.outlined(
                tooltip: 'Previous artwork',
                onPressed: () => _move(-1),
                style: IconButton.styleFrom(
                  foregroundColor: AppTheme.heroSoftIvory,
                  side: AppTheme.spotlightControlSide,
                ),
                icon: const Icon(Icons.arrow_back),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${_currentIndex + 1} of ${_slides.length}',
                  style: AppTheme.spotlightBody,
                ),
              ),
              IconButton.outlined(
                tooltip: 'Next artwork',
                onPressed: () => _move(1),
                style: IconButton.styleFrom(
                  foregroundColor: AppTheme.heroSoftIvory,
                  side: AppTheme.spotlightControlSide,
                ),
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ],
      ],
    );

    return ColoredBox(
      color: AppTheme.deepClay,
      child: Padding(padding: const EdgeInsets.all(20), child: artworkArea),
    );
  }
}
