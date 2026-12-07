import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';

class GalleryIntro extends StatefulWidget {
  const GalleryIntro({
    super.key,
    required this.onSearch,
    required this.onExplore,
  });

  final Future<void> Function(String query) onSearch;
  final VoidCallback onExplore;

  @override
  State<GalleryIntro> createState() => _GalleryIntroState();
}

class _GalleryIntroState extends State<GalleryIntro> {
  final _searchController = TextEditingController();
  int _searchSubmission = 0;
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchSubmission++;
    setState(() {
      _searchController.clear();
      _isSearching = false;
    });
    widget.onSearch('');
  }

  Future<void> _submitSearch(String query) async {
    final submittedQuery = query.trim();
    final submission = ++_searchSubmission;
    setState(() => _isSearching = true);
    await widget.onSearch(submittedQuery);
    if (!mounted || submission != _searchSubmission) return;

    setState(() => _isSearching = false);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted ||
        submission != _searchSubmission ||
        _searchController.text.trim() != submittedQuery) {
      return;
    }
    widget.onExplore();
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
                      style: AppTheme.heroControl,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close),
                                onPressed: _clearSearch,
                              ),
                        constraints: const BoxConstraints(minHeight: 56),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 15,
                        ),
                        labelText: 'Search the collection',
                        hintText: 'Try Monet or landscapes',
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
                      onSubmitted: _submitSearch,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.heroTerracotta,
                            foregroundColor: AppTheme.onInkStrong,
                            minimumSize: const Size(0, 52),
                            textStyle: AppTheme.heroControl,
                          ),
                          onPressed: () =>
                              _submitSearch(_searchController.text),
                          icon: const Icon(Icons.search),
                          label: const Text('Search'),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.heroSoftIvory,
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: widget.onExplore,
                          child: const Text('Explore the collection ↓'),
                        ),
                      ],
                    ),
                    if (_isSearching)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Semantics(
                          liveRegion: true,
                          child: const Text(
                            'Searching…',
                            style: AppTheme.heroBody,
                          ),
                        ),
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
