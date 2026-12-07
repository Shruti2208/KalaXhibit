import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';

class EmptyCollection extends StatelessWidget {
  const EmptyCollection({
    super.key,
    required this.compact,
    required this.isSearching,
  });

  final bool compact;
  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 280 : 340),
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: compact ? 32 : 40,
      ),
      decoration: BoxDecoration(
        color: AppTheme.heroPanel,
        border: Border.all(color: AppTheme.heroPanelBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 84 : 112,
                height: compact ? 64 : 84,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppTheme.deepClay,
                  border: Border.all(color: AppTheme.heroGold, width: 2),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTheme.heroIvory,
                    border: Border.all(color: AppTheme.heroGold, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  'We’ve hit a blank canvas.',
                  textAlign: TextAlign.center,
                  style: AppTheme.heroTitle.copyWith(
                    fontSize: compact ? 32 : 48,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isSearching
                    ? 'No artworks match. Try a different keyword or artwork type.'
                    : 'There are no artworks to display right now.',
                textAlign: TextAlign.center,
                style: AppTheme.heroBody,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
