import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';

class SavedResultsBanner extends StatelessWidget {
  const SavedResultsBanner({
    super.key,
    required this.isOffline,
    required this.isRefreshing,
    this.onRefresh,
  });

  final bool isOffline;
  final bool isRefreshing;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.frameBackground,
        border: Border.all(color: AppTheme.heroSand),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.wifi_off : Icons.sync_problem,
            color: AppTheme.heroTerracotta,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOffline
                            ? 'You’re offline'
                            : isRefreshing
                            ? 'Refreshing the collection…'
                            : 'Unable to refresh the collection',
                        style: const TextStyle(
                          color: AppTheme.heroInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Showing previously loaded artworks.',
                        style: AppTheme.mutedLabel,
                      ),
                    ],
                  ),
                ),
                if (!isOffline)
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.heroTerracotta,
                    ),
                    onPressed: onRefresh,
                    child: const Text('Refresh'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
