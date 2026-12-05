import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

// Reports the browser's connection status, including when no API request is made.
Stream<bool> watchBrowserOnline() {
  final controller = StreamController<bool>();
  final window = web.window;
  final listener = ((web.Event _) {
    controller.add(window.navigator.onLine);
  }).toJS;

  // Send the current status immediately, then report changes from the browser.
  controller.onListen = () {
    window.addEventListener('online', listener);
    window.addEventListener('offline', listener);
    controller.add(window.navigator.onLine);
  };
  // Stop listening to browser events when the gallery stops watching.
  controller.onCancel = () {
    window.removeEventListener('online', listener);
    window.removeEventListener('offline', listener);
  };

  return controller.stream.distinct();
}
