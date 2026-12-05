import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'browser_connection.dart'
    if (dart.library.js_interop) 'browser_connection_web.dart';

final browserOnlineProvider = StreamProvider.autoDispose<bool>((ref) {
  return watchBrowserOnline();
});
