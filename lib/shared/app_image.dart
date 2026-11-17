import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Whether [source] names an image bundled with the app (under `assets/`)
/// rather than a network URL.
bool isAssetImage(String source) => source.startsWith('assets/');

/// An [ImageProvider] for either a bundled asset path or a network URL.
/// Network images are cached on disk.
ImageProvider appImageProvider(String source) {
  if (isAssetImage(source)) return AssetImage(source);
  return CachedNetworkImageProvider(source);
}

/// Shows an image from a bundled asset path or a network URL.
///
/// Mirrors the parts of [CachedNetworkImage] the app uses, so call sites can
/// accept either kind of source. [placeholder] only applies to network
/// images; bundled assets load synchronously.
class AppImage extends StatelessWidget {
  const AppImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit,
    this.placeholder,
    this.errorWidget,
  });

  final String source;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final WidgetBuilder? placeholder;
  final WidgetBuilder? errorWidget;

  @override
  Widget build(BuildContext context) {
    if (isAssetImage(source)) {
      return Image.asset(
        source,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: errorWidget == null
            ? null
            : (context, _, __) => errorWidget!(context),
      );
    }
    return CachedNetworkImage(
      imageUrl: source,
      width: width,
      height: height,
      fit: fit,
      placeholder:
          placeholder == null ? null : (context, _) => placeholder!(context),
      errorWidget: errorWidget == null
          ? null
          : (context, _, __) => errorWidget!(context),
    );
  }
}
