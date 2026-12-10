import 'dart:typed_data';

/// One `<item>` of an icon pack's `appfilter.xml`, with its artwork resolved.
class IconPackEntry {
  const IconPackEntry({
    required this.packageName,
    required this.activity,
    required this.drawable,
    this.image,
    this.extension,
  });

  final String packageName;
  final String? activity;
  final String drawable;

  /// Artwork bytes, or `null` when the drawable couldn't be found or is a
  /// vector/adaptive XML drawable that can't be used as a picture.
  final Uint8List? image;
  final String? extension;

  bool get hasImage => image != null;
  String get componentKey => activity == null ? packageName : '$packageName/$activity';
}

class IconPackContents {
  const IconPackContents({required this.entries, required this.source});

  final List<IconPackEntry> entries;

  /// Where `appfilter.xml` was read from, for the import summary.
  final String source;

  int get resolved => entries.where((e) => e.hasImage).length;
}
