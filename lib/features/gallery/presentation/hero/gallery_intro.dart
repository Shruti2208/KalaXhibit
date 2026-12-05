import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';

class GalleryIntro extends StatefulWidget {
  const GalleryIntro({
    super.key,
    required this.searchLocked,
    required this.onSearch,
    required this.onExplore,
  });

  final bool searchLocked;
  final ValueChanged<String> onSearch;
  final VoidCallback onExplore;

  @override
  State<GalleryIntro> createState() => _GalleryIntroState();
}

class _GalleryIntroState extends State<GalleryIntro> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    setState(_searchController.clear);
    widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.heroPanel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 440;
          return Padding(
            padding: EdgeInsets.all(compact ? 24 : 40),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ColoredBox(
                      color: AppTheme.heroIvory,
                      child: Image.asset(
                        AppTheme.logoAsset,
                        width: AppTheme.logoWidth,
                        fit: BoxFit.contain,
                        semanticLabel: AppTheme.logoLabel,
                      ),
                    ),
                    SizedBox(height: compact ? 24 : 32),
                    Semantics(
                      header: true,
                      child: Text.rich(
                        const TextSpan(
                          children: [
                            TextSpan(text: 'Discover '),
                            TextSpan(
                              text: 'art',
                              style: TextStyle(
                                color: AppTheme.heroTerracotta,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            TextSpan(text: ' across time and cultures.'),
                          ],
                        ),
                        style: AppTheme.heroTitle.copyWith(
                          fontSize: compact ? 34 : 48,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Explore artworks from the Cleveland Museum of Art.',
                      style: AppTheme.heroBody,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _searchController,
                      readOnly: widget.searchLocked,
                      style: AppTheme.heroControl,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppTheme.heroSand,
                        ),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close),
                                onPressed: widget.searchLocked
                                    ? null
                                    : _clearSearch,
                              ),
                        constraints: const BoxConstraints(minHeight: 56),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 15,
                        ),
                        labelText: 'Search Monet, Hurd, or landscapes…',
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        labelStyle: AppTheme.heroControl.copyWith(
                          color: AppTheme.heroSand,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.heroSand),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppTheme.heroTerracotta,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: widget.onSearch,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.heroTerracotta,
                        foregroundColor: AppTheme.onInkStrong,
                        minimumSize: const Size(0, 52),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        textStyle: AppTheme.heroControl,
                      ),
                      onPressed: widget.onExplore,
                      child: const Text('Explore the collection ↓'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
