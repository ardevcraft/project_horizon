import 'dart:typed_data';

import '../entities/theme_project.dart';

/// Reads and writes `.hztheme` packs (a zip with `theme.json` at its root).
abstract interface class ThemePackageRepository {
  /// Opens a pack. Throws [ThemeFormatException] when it isn't a usable theme.
  ThemeProject open(Uint8List bytes);

  /// Writes [project] as a complete pack.
  Uint8List pack(ThemeProject project);
}

class ThemeFormatException implements Exception {
  const ThemeFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}
