import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../data/artwork_type.dart';

class CollectionHeader extends StatefulWidget {
  const CollectionHeader({
    super.key,
    required this.query,
    required this.onTypeChanged,
  });

  final String? query;
  final ValueChanged<ArtworkType> onTypeChanged;

  @override
  State<CollectionHeader> createState() => _CollectionHeaderState();
}

class _CollectionHeaderState extends State<CollectionHeader> {
  ArtworkType _selectedType = ArtworkType.all;

  void _selectType(ArtworkType type) {
    setState(() => _selectedType = type);
    widget.onTypeChanged(type);
  }

  @override
  Widget build(BuildContext context) {
    final searchTerm = widget.query;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(switch (searchTerm) {
            null => 'Collection',
            '' => 'Explore the collection',
            _ => 'Results for “$searchTerm”',
          }, style: AppTheme.collectionHeading),
        ),
        Text(
          searchTerm == null || searchTerm.isEmpty
              ? 'Cleveland Museum of Art'
              : 'The museum searches titles, artists, and other catalogue '
                    'text, including descriptions and inscriptions.',
          style: AppTheme.heroBody,
        ),
        const SizedBox(height: 12),
        const Text('Artwork type', style: AppTheme.artworkLabelTitle),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final type in ArtworkType.values)
              ChoiceChip(
                label: Text(type.label),
                selected: _selectedType == type,
                onSelected: (selected) {
                  if (selected) _selectType(type);
                },
                materialTapTargetSize: MaterialTapTargetSize.padded,
                backgroundColor: AppTheme.heroPanel,
                selectedColor: AppTheme.heroGold,
                checkmarkColor: AppTheme.heroInk,
                side: BorderSide(
                  color: _selectedType == type
                      ? AppTheme.heroGold
                      : AppTheme.heroPanelBorder,
                ),
                labelStyle: TextStyle(
                  color: _selectedType == type
                      ? AppTheme.heroInk
                      : AppTheme.heroSoftIvory,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
