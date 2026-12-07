import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'artwork_page.dart';
import 'artwork_type.dart';
import 'cached_page.dart';
import 'api_config.dart';
import 'artwork.dart';

class ArtworkRepository {
  ArtworkRepository(this._client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _now;
  final _cache = <Uri, CachedPage>{};
  DateTime? _rateLimitedUntil;

  Future<Artwork?> fetchArtwork(int id) async {
    for (final cached in _cache.values) {
      for (final artwork in cached.page.artworks) {
        if (artwork.id == id) return artwork;
      }
    }

    // Request compact JSON explicitly. The bare URL can fail on cross-origin requests.
    final uri = Uri.https(ApiConfig.host, '${ApiConfig.artworksPath}$id', {
      'indent': '0',
    });
    final response = await _client.get(uri).timeout(ApiConfig.requestTimeout);
    if (response.statusCode == 404) return null;
    final json = _decodeResponse(response);
    if (json is! Map<String, dynamic> ||
        json['data'] is! Map<String, dynamic>) {
      throw const FormatException('Expected a Cleveland artwork record.');
    }
    final record = json['data'] as Map<String, dynamic>;
    if (record['share_license_status'] != 'CC0') return null;

    final artwork = Artwork.fromJson(record);
    if (artwork == null || artwork.id != id) {
      throw const FormatException('Unexpected Cleveland artwork ID.');
    }
    return artwork;
  }

  Future<ArtworkPage> fetchPage({
    String query = '',
    ArtworkType artworkType = ArtworkType.all,
    int offset = 0,
    int limit = ApiConfig.defaultPageSize,
    bool bypassCache = false,
  }) async {
    if (offset < 0) {
      throw ArgumentError('Offset must be zero or greater.');
    }

    if (limit < 1 || limit > ApiConfig.maximumPageSize) {
      throw ArgumentError(
        'Limit must be between 1 and ${ApiConfig.maximumPageSize}.',
      );
    }

    final parameters = <String, String>{
      'cc0': '1', // Only include artworks Cleveland marks as public domain.
      'has_image': '1',
      // The offset tells Cleveland how many results to skip.
      // With 12 results per page, offset 0 gets results 1–12,
      // offset 12 gets 13–24, and offset 24 gets 25 onward.
      'skip': offset.toString(),
      'limit': limit.toString(),
      'fields': ApiConfig.artworkFields,
      'type': ?artworkType.apiValue,
    };

    final searchTerm = query.trim();
    if (searchTerm.isNotEmpty) {
      parameters['q'] = searchTerm;
    }

    final uri = Uri.https(ApiConfig.host, ApiConfig.artworksPath, parameters);

    // The URI identifies the query and page. Reuse a fresh result unless
    // the caller asked to refresh, and keep recently used pages near the end.
    final cached = _cache.remove(uri);
    if (cached != null) {
      _cache[uri] = cached;
      if (!bypassCache && _now().isBefore(cached.expiresAt)) {
        return cached.page;
      }
    }

    // During a cooldown, show a saved page if one exists and skip the network.
    final limitedUntil = _rateLimitedUntil;
    if (limitedUntil != null && _now().isBefore(limitedUntil)) {
      if (cached != null) return cached.page.asStale();
      throw const ArtworkRequestException(429);
    }

    try {
      final page = await _fetchFromNetwork(uri, offset);
      // Cache only parsed successes, including pages with zero results.
      _cache.remove(uri);
      _cache[uri] = CachedPage(page, _now().add(ApiConfig.cacheLifetime));
      if (_cache.length > ApiConfig.maximumCachedPages) {
        _cache.remove(_cache.keys.first);
      }
      return page;
    } on ArtworkRequestException catch (error) {
      // A temporary failure can fall back to saved results for this page.
      if (cached != null &&
          (error.statusCode == 408 ||
              error.statusCode == 429 ||
              error.statusCode >= 500)) {
        return cached.page.asStale();
      }
      rethrow;
    } on FormatException {
      if (cached != null) return cached.page.asStale();
      rethrow;
    } on TimeoutException {
      if (cached != null) return cached.page.asStale();
      rethrow;
    } on http.ClientException {
      if (cached != null) return cached.page.asStale();
      rethrow;
    }
  }

  Future<ArtworkPage> _fetchFromNetwork(Uri uri, int offset) async {
    final response = await _client.get(uri).timeout(ApiConfig.requestTimeout);
    return ArtworkPage.fromJson(_decodeResponse(response), offset: offset);
  }

  Object? _decodeResponse(http.Response response) {
    if (response.statusCode != 200) {
      if (response.statusCode == 429) {
        _rateLimitedUntil = _now().add(ApiConfig.rateLimitCooldown);
      }
      throw ArtworkRequestException(response.statusCode);
    }

    // Invalid JSON propagates as an error and never replaces a cached page.
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}

class ArtworkRequestException implements Exception {
  const ArtworkRequestException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'Cleveland artwork request failed ($statusCode).';
}
