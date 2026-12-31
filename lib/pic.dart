import 'dart:math' as math;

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
  if (src.isEmpty) return Container(key: key, width: width, height: height, color: const Color(0xFFF5F5F5));
  if (!isWebImage(src)) {
    return Image.asset(src, key: key, width: width, height: height, fit: fit, alignment: alignment, filterQuality: filterQuality, color: color);
  }
  // Decode big web photos at the size they are shown, so scrolling stays smooth.
  return LayoutBuilder(builder: (context, box) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Longest side of the box, so BoxFit.cover never has to upscale a portrait photo.
    final bw = width ?? (box.maxWidth.isFinite ? box.maxWidth : 0);
    final bh = height ?? (box.maxHeight.isFinite ? box.maxHeight : 0);
    final side = math.max(bw, bh);
    return _net(src, key, width, height, fit, alignment, filterQuality, color, side <= 0 ? null : (side * dpr).round());
  });
}

Widget _net(String src, Key? key, double? width, double? height, BoxFit? fit, AlignmentGeometry alignment, FilterQuality filterQuality, Color? color, int? cacheWidth) {
  return Image.network(
    src,
    key: key,
    cacheWidth: cacheWidth,
    gaplessPlayback: true,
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
