import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Image work done with the engine's own codecs, so no extra package is needed.
abstract final class ImageTools {
  /// Decodes [bytes] and returns its pixel size, or `null` if it can't be read.
  static Future<ui.Size?> sizeOf(Uint8List bytes) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final size = ui.Size(descriptor.width.toDouble(), descriptor.height.toDouble());
      descriptor.dispose();
      buffer.dispose();
      return size;
    } on Object {
      return null;
    }
  }

  /// Scales [bytes] to fit inside [maxWidth]×[maxHeight] (keeping the aspect
  /// ratio, never enlarging) and returns a PNG. `null` if it can't be decoded.
  static Future<Uint8List?> fitPng(Uint8List bytes, {required int maxWidth, required int maxHeight}) async {
    final size = await sizeOf(bytes);
    if (size == null) return null;
    final scale = [maxWidth / size.width, maxHeight / size.height, 1.0].reduce((a, b) => a < b ? a : b);
    final w = (size.width * scale).round().clamp(1, maxWidth);
    final h = (size.height * scale).round().clamp(1, maxHeight);
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: w, targetHeight: h);
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      codec.dispose();
      return data?.buffer.asUint8List();
    } on Object {
      return null;
    }
  }

  /// Renders an SVG into a [size]×[size] PNG, centered and scaled to fit.
  /// `null` if the SVG can't be parsed.
  static Future<Uint8List?> svgToPng(Uint8List bytes, {int size = 256}) async {
    try {
      final info = await vg.loadPicture(SvgBytesLoader(bytes), null);
      final w = info.size.width;
      final h = info.size.height;
      if (w <= 0 || h <= 0) {
        info.picture.dispose();
        return null;
      }
      final scale = size / (w > h ? w : h);
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)
        ..translate((size - w * scale) / 2, (size - h * scale) / 2)
        ..scale(scale);
      canvas.drawPicture(info.picture);
      info.picture.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(size, size);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      picture.dispose();
      return data?.buffer.asUint8List();
    } on Object {
      return null;
    }
  }

  /// Keeps icon artwork as-is when it's a sensible size; otherwise scales it
  /// to 256 px PNG so a pack with thousands of icons stays small. SVGs are
  /// always rendered to 256 px PNG, since the launcher can't read SVG.
  /// Returns `(bytes, extension)`, or `null` if it isn't a readable image.
  static Future<(Uint8List, String)?> prepareIcon(Uint8List bytes, String extension) async {
    if (extension == 'svg') {
      final png = await svgToPng(bytes);
      return png == null ? null : (png, 'png');
    }
    final size = await sizeOf(bytes);
    if (size == null) return null;
    final tooBig = size.width > 512 || size.height > 512 || bytes.length > 1024 * 1024;
    if (!tooBig) return (bytes, extension);
    final png = await fitPng(bytes, maxWidth: 256, maxHeight: 256);
    return png == null ? null : (png, 'png');
  }

  /// Captures the widget under [boundary] as a PNG at [pixelRatio].
  static Future<Uint8List?> capture(RenderRepaintBoundary boundary, {double pixelRatio = 2}) async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }
}
