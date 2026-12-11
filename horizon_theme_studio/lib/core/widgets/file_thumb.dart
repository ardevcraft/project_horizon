import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Thumbnail for a picked file: SVG drawn as vector, anything else decoded at
/// a small size.
class FileThumb extends StatelessWidget {
  const FileThumb({super.key, required this.name, required this.bytes, this.size = 40});

  final String name;
  final Uint8List bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final broken = Icon(Icons.broken_image_outlined, size: size * 0.6);
    final Widget child = name.toLowerCase().endsWith('.svg')
        ? SvgPicture.memory(bytes, width: size, height: size, placeholderBuilder: (_) => broken)
        : Image.memory(
            bytes,
            cacheWidth: (size * 3).round(),
            gaplessPlayback: true,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => broken,
          );
    return SizedBox.square(dimension: size, child: child);
  }
}
