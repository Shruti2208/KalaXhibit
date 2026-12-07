import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../data/artwork.dart';
import '../detail/artwork_detail_screen.dart';
import '../shared/artwork_image.dart';

class ArtworkCard extends StatelessWidget {
  const ArtworkCard({super.key, required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Text(
        'Image unavailable',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.heroSoftIvory),
      ),
    );
    final imageUri = artwork.imageUri;
    Widget image = placeholder;

    if (imageUri != null) {
      image = ArtworkImage(uri: imageUri, placeholder: placeholder);
    }
    final captionParts = <String>[];

    final creator = artwork.creatorCredit;
    if (creator != null) {
      captionParts.add(creator);
    }

    final date = artwork.dateLabel;
    if (date != null) {
      captionParts.add(date);
    }

    final caption = captionParts.join(' · ');
    final aspectRatio = artwork.imageAspectRatio;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.deepClay,
        boxShadow: [AppTheme.frameShadow],
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: AppTheme.heroPanelBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          button: true,
          child: InkWell(
            focusColor: AppTheme.heroGold.withAlpha(90),
            onTap: () => ArtworkDetailScreen.open(context, artwork),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: (aspectRatio ?? 1.25)
                      .clamp(0.65, 2.4)
                      .toDouble(),
                  child: ColoredBox(color: AppTheme.heroPanel, child: image),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              artwork.title,
                              style: AppTheme.artworkLabelTitle,
                            ),
                            if (caption.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(caption, style: AppTheme.artworkLabelCredit),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right,
                        color: AppTheme.heroSoftIvory,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
