import 'package:flutter/material.dart';

/// Product and category pictures can be bundled assets (sample catalogue)
/// or web URLs (live catalogue from api.gulsera.com). These helpers pick the right loader.
bool isWebImage(String src) => src.startsWith('http');

ImageProvider gProvider(String src) => isWebImage(src) ? NetworkImage(src) : AssetImage(src) as ImageProvider;

/// Drop-in for Image.asset that also loads web images, with a soft fade-in.
Widget gImage(
  String src, {
  Key? key,
  double? width,
  double? height,
  BoxFit? fit,
  AlignmentGeometry alignment = Alignment.center,
  FilterQuality filterQuality = FilterQuality.medium,
  Color? color,
}) {
  if (!isWebImage(src)) {
    return Image.asset(src, key: key, width: width, height: height, fit: fit, alignment: alignment, filterQuality: filterQuality, color: color);
  }
  return Image.network(
    src,
    key: key,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    filterQuality: filterQuality,
    color: color,
    frameBuilder: (_, child, frame, sync) => sync
        ? child
        : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: const Duration(milliseconds: 300), curve: Curves.easeOut, child: child),
    errorBuilder: (_, _, _) => Container(
      width: width,
      height: height,
      color: const Color(0xFFF5F5F5),
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: Color(0xFFBBBBBB)),
    ),
  );
}
