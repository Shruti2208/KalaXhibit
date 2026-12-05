import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../data/api_config.dart';
import 'open_external_link.dart'
    if (dart.library.js_interop) 'open_external_link_web.dart';

class GalleryFooter extends StatelessWidget {
  const GalleryFooter({super.key, required this.sidePadding});

  final double sidePadding;

  @override
  Widget build(BuildContext context) {
    const brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Kala'),
              TextSpan(
                text: 'X',
                style: TextStyle(color: AppTheme.heroGold),
              ),
              TextSpan(text: 'hibit.'),
            ],
          ),
          style: TextStyle(
            color: AppTheme.heroSoftIvory,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        Text(
          AppTheme.tagline,
          style: TextStyle(
            color: AppTheme.heroSoftIvory,
            fontStyle: FontStyle.italic,
            fontSize: 16,
          ),
        ),
      ],
    );
    final source = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'OUR DATA SOURCE',
          style: TextStyle(color: AppTheme.heroGold, letterSpacing: 0.8),
        ),
        Semantics(
          link: true,
          child: Tooltip(
            message: 'Opens in a new tab',
            child: TextButton.icon(
              onPressed: () => openExternalLink(ApiConfig.openAccessUrl),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.heroSoftIvory,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 48),
              ),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text(
                'Cleveland Museum of Art',
                style: TextStyle(
                  fontSize: 17,
                  decoration: TextDecoration.underline,
                  decorationColor: AppTheme.heroSoftIvory,
                ),
              ),
            ),
          ),
        ),
        const Text('Open Access Collection', style: AppTheme.heroBody),
      ],
    );

    return ColoredBox(
      color: AppTheme.heroPanel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth - 2 * sidePadding < 580;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              sidePadding,
              stacked ? 20 : 28,
              sidePadding,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (stacked) ...[
                  brand,
                  const SizedBox(height: 20),
                  source,
                ] else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Flexible(child: brand),
                      const SizedBox(width: 24),
                      Flexible(child: source),
                    ],
                  ),
                const SizedBox(height: 16),
                const Divider(color: AppTheme.heroPanelBorder),
                const SizedBox(height: 12),
                const Text(
                  'An independent digital art discovery experience.',
                  style: AppTheme.heroBody,
                ),
                const SizedBox(height: 48),

              ],
            ),
          );
        },
      ),
    );
  }
}
