import 'artwork_page.dart';

class CachedPage {
  const CachedPage(this.page, this.expiresAt);

  final ArtworkPage page;
  final DateTime expiresAt;
}