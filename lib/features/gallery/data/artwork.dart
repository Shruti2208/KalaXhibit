class Artwork {
  const Artwork({
    required this.id,
    required this.title,
    this.creatorCredit,
    this.dateLabel,
    this.imageUri,
    this.imageAspectRatio,
    this.technique,
    this.description,
    this.creditLine,
  });

  final int id;
  final String title;
  final String? creatorCredit;
  final String? dateLabel;
  final Uri? imageUri;
  final double? imageAspectRatio;
  final String? technique;
  final String? description;
  final String? creditLine;

  static Artwork? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;

    final id = json['id'];
    // Skip records without a stable artwork ID.
    if (id is! int || id <= 0) return null;

    final images = json['images'];
    final webImage = images is Map ? images['web'] : null;
    // Default a missing title. Other missing fields stay optional.
    return Artwork(
      id: id,
      title: _nonBlankText(json['title']) ?? 'Untitled',
      creatorCredit: _creatorCredit(json['creators']),
      dateLabel: _nonBlankText(json['creation_date']),
      imageUri: _webImageUri(webImage),
      imageAspectRatio: _imageAspectRatio(webImage),
      technique: _nonBlankText(json['technique']),
      description: _nonBlankText(json['description']),
      creditLine: _nonBlankText(json['creditline']),
    );
  }

  static String? _creatorCredit(Object? creators) {
    if (creators is! List) return null;
    for (final creator in creators) {
      if (creator is! Map) continue;
      final description = _nonBlankText(creator['description']);
      if (description != null) return description;
    }
    return null;
  }

  static Uri? _webImageUri(Object? webImage) {
    if (webImage is! Map) return null;

    final url = _nonBlankText(webImage['url']);
    if (url == null) return null;

    final uri = Uri.tryParse(url);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? uri
        : null;
  }

  static double? _imageAspectRatio(Object? webImage) {
    if (webImage is! Map) return null;

    final width = double.tryParse(webImage['width'].toString());
    final height = double.tryParse(webImage['height'].toString());
    if (width == null || height == null || width <= 0 || height <= 0) {
      return null;
    }

    final ratio = width / height;
    return ratio.isFinite && ratio > 0 ? ratio : null;
  }

  static String? _nonBlankText(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}
