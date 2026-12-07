class ApiConfig {
  ApiConfig._();

  static const host = 'openaccess-api.clevelandart.org';
  static const openAccessUrl = 'https://www.clevelandart.org/open-access-api';
  static const artworksPath = '/api/artworks/';
  static const artworkFields =
      'id,title,creation_date,creators,images,technique,description,creditline';

  static const defaultPageSize = 12;
  static const maximumPageSize = 1000;
  static const requestTimeout = Duration(seconds: 8);
  static const cacheLifetime = Duration(minutes: 10);
  static const maximumCachedPages = 20;
  static const rateLimitCooldown = Duration(seconds: 30);
}
