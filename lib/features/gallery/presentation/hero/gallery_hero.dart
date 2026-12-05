import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../data/artwork.dart';
import 'spotlight_section.dart';

class GalleryHero extends StatelessWidget {
  const GalleryHero({super.key, required this.intro, this.spotlightArtworks});

  final Widget intro;
  final List<Artwork>? spotlightArtworks;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));

    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 802;

        return Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppTheme.heroPanelBorder),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: AppTheme.heroPanel,
              child: Flex(
                direction: stacked ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: stacked
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.start,
                children: [
                  Expanded(flex: stacked ? 0 : 2, child: intro),
                  Offstage(
                    offstage: stacked && spotlightArtworks == null,
                    child: SpotlightSlot(
                      artworks: spotlightArtworks,
                      width: stacked ? null : constraints.maxWidth * 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
