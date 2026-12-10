import 'dart:typed_data';

import '../entities/icon_pack.dart';

abstract interface class IconPackRepository {
  /// Reads a standard Android icon pack (Nova/ADW/Apex style, with an
  /// `appfilter.xml`). Throws [IconPackException] if it isn't one.
  IconPackContents readApk(Uint8List apkBytes);
}

class IconPackException implements Exception {
  const IconPackException(this.message);
  final String message;

  @override
  String toString() => message;
}
