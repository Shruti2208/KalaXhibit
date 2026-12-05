import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'artwork_repository.dart';

final artworkRepositoryProvider = Provider<ArtworkRepository>((ref) {
  final client = http.Client();

  ref.onDispose(() {
    client.close();
  });

  return ArtworkRepository(client);
});