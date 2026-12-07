import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connectivity/browser_online_provider.dart';
import '../state/gallery_view_model.dart';

class ArtworkImage extends ConsumerStatefulWidget {
  const ArtworkImage({
    super.key,
    required this.uri,
    required this.placeholder,
    this.excludeFromSemantics = false,
  });

  final Uri uri;
  final Widget placeholder;
  final bool excludeFromSemantics;

  @override
  ConsumerState<ArtworkImage> createState() => _ArtworkImageState();
}

class _ArtworkImageState extends ConsumerState<ArtworkImage> {
  int _retryVersion = 0;
  int _attempt = 0;
  bool _failed = false;

  @override
  void didUpdateWidget(covariant ArtworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uri != widget.uri) {
      _attempt = _retryVersion;
      _failed = false;
    }
  }

  void _retryIfFailed() {
    if (!_failed ||
        _attempt == _retryVersion ||
        ref.read(browserOnlineProvider).asData?.value == false) {
      return;
    }

    setState(() {
      _attempt = _retryVersion;
      _failed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(browserOnlineProvider, (previous, current) {
      if (previous?.asData?.value == false && current.asData?.value == true) {
        _retryVersion++;
        _retryIfFailed();
      }
    });
    ref.listen(galleryProvider, (previous, current) {
      final gallery = current.asData?.value;
      if (previous?.asData?.value.loadingMore == true &&
          gallery != null &&
          !gallery.busy &&
          !gallery.loadMoreFailed) {
        _retryVersion++;
        _retryIfFailed();
      }
    });

    final provider = NetworkImage(
      widget.uri.toString(),
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Flutter's HTML image renderer divides by zero when its box collapses.
        if (constraints.maxWidth == 0 || constraints.maxHeight == 0) {
          return const SizedBox.shrink();
        }
        return _buildImage(provider);
      },
    );
  }

  Widget _buildImage(NetworkImage provider) {
    return Image(
      key: ValueKey((widget.uri, _attempt)),
      image: kIsWeb ? _ArtworkNetworkImage(provider) : provider,
      fit: BoxFit.contain,
      excludeFromSemantics: widget.excludeFromSemantics,
      errorBuilder: (context, error, stackTrace) {
        if (!_failed) {
          _failed = true;
          // The request can report its failure after the browser reconnects.
          if (_attempt != _retryVersion) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _retryIfFailed();
            });
          }
        }
        return widget.placeholder;
      },
    );
  }
}

class _ArtworkNetworkImage extends ImageProvider<NetworkImage> {
  const _ArtworkNetworkImage(this.provider);

  final NetworkImage provider;

  @override
  Future<NetworkImage> obtainKey(ImageConfiguration configuration) =>
      provider.obtainKey(configuration);

  @override
  ImageStreamCompleter loadImage(
    NetworkImage key,
    ImageDecoderCallback decode,
  ) {
    final completer = provider.loadImage(key, decode);
    // Flutter Web can retain failed HTML image streams in the pending cache.
    completer.addEphemeralErrorListener((error, stackTrace) {
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return completer;
  }

  @override
  bool operator ==(Object other) =>
      other is _ArtworkNetworkImage && other.provider == provider;

  @override
  int get hashCode => provider.hashCode;
}
