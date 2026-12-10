import 'dart:typed_data';

import 'android_binary_xml.dart';

/// Minimal reader for `resources.arsc`: maps `drawable`/`mipmap` resource
/// names to the file inside the APK, picking the highest-density bitmap.
///
/// Needed because release builds usually shorten resource paths
/// (`res/drawable-xxhdpi-v4/whatsapp.png` becomes `res/Ab.png`).
abstract final class AndroidResourceTable {
  static const _bitmapTypes = {'drawable', 'mipmap'};
  static const _bitmapExtensions = ['.png', '.webp', '.jpg', '.jpeg'];

  // ResTable_type flags.
  static const _flagSparse = 0x01;
  static const _flagOffset16 = 0x02;
  // ResTable_entry flags.
  static const _entryComplex = 0x0001;
  static const _entryCompact = 0x0008;

  /// Returns resource name → APK path of its best bitmap.
  static Map<String, String> bitmapPaths(Uint8List bytes) {
    final d = ByteData.sublistView(bytes);
    if (bytes.length < 12 || d.getUint16(0, Endian.little) != ResChunk.table) return const {};

    final best = <String, (int, String)>{}; // name → (density score, path)
    ResStringPool? values;
    var offset = d.getUint16(2, Endian.little);
    final total = d.getUint32(4, Endian.little).clamp(0, bytes.length);

    while (offset + 8 <= total) {
      final type = d.getUint16(offset, Endian.little);
      final size = d.getUint32(offset + 4, Endian.little);
      if (size < 8 || offset + size > total) break;
      if (type == ResChunk.stringPool) {
        values = ResStringPool.parse(d, offset);
      } else if (type == ResChunk.tablePackage && values != null) {
        _readPackage(d, offset, size, values, best);
      }
      offset += size;
    }
    return {for (final e in best.entries) e.key: e.value.$2};
  }

  static void _readPackage(
    ByteData d,
    int pkg,
    int pkgSize,
    ResStringPool values,
    Map<String, (int, String)> best,
  ) {
    final headerSize = d.getUint16(pkg + 2, Endian.little);
    final typeStringsAt = d.getUint32(pkg + 268, Endian.little);
    final keyStringsAt = d.getUint32(pkg + 276, Endian.little);
    final typeNames = ResStringPool.parse(d, pkg + typeStringsAt);
    final keys = ResStringPool.parse(d, pkg + keyStringsAt);

    var offset = pkg + headerSize;
    final end = pkg + pkgSize;
    while (offset + 8 <= end) {
      final type = d.getUint16(offset, Endian.little);
      final size = d.getUint32(offset + 4, Endian.little);
      if (size < 8 || offset + size > end) break;
      if (type == ResChunk.tableType) {
        try {
          _readType(d, offset, typeNames, keys, values, best);
        } on RangeError {
          // A malformed chunk: skip it and keep the rest of the table.
        }
      }
      offset += size;
    }
  }

  static void _readType(
    ByteData d,
    int chunk,
    ResStringPool typeNames,
    ResStringPool keys,
    ResStringPool values,
    Map<String, (int, String)> best,
  ) {
    final headerSize = d.getUint16(chunk + 2, Endian.little);
    final id = d.getUint8(chunk + 8);
    final flags = d.getUint8(chunk + 9);
    final entryCount = d.getUint32(chunk + 12, Endian.little);
    final entriesStart = d.getUint32(chunk + 16, Endian.little);
    final typeName = typeNames[id - 1];
    if (typeName == null || !_bitmapTypes.contains(typeName)) return;

    // ResTable_config starts at chunk + 20; density is its u16 at +14.
    final density = d.getUint16(chunk + 20 + 14, Endian.little);
    final score = switch (density) {
      0xFFFF || 0xFFFE => 1, // anydpi / nodpi
      0 => 2, // default (mdpi)
      _ => density,
    };

    final indexAt = chunk + headerSize;
    final entries = <int>[]; // byte offsets from entriesStart
    if (flags & _flagSparse != 0) {
      for (var i = 0; i < entryCount; i++) {
        entries.add(d.getUint16(indexAt + i * 4 + 2, Endian.little) * 4);
      }
    } else if (flags & _flagOffset16 != 0) {
      for (var i = 0; i < entryCount; i++) {
        final o = d.getUint16(indexAt + i * 2, Endian.little);
        if (o != 0xFFFF) entries.add(o * 4);
      }
    } else {
      for (var i = 0; i < entryCount; i++) {
        final o = d.getUint32(indexAt + i * 4, Endian.little);
        if (o != 0xFFFFFFFF) entries.add(o);
      }
    }

    for (final rel in entries) {
      final e = chunk + entriesStart + rel;
      final entryFlags = d.getUint16(e + 2, Endian.little);
      if (entryFlags & _entryComplex != 0) continue;
      final int keyIndex;
      final int dataType;
      final int data;
      if (entryFlags & _entryCompact != 0) {
        keyIndex = d.getUint16(e, Endian.little);
        dataType = entryFlags >> 8;
        data = d.getUint32(e + 4, Endian.little);
      } else {
        keyIndex = d.getUint32(e + 4, Endian.little);
        final entrySize = d.getUint16(e, Endian.little);
        final value = e + entrySize;
        dataType = d.getUint8(value + 3);
        data = d.getUint32(value + 4, Endian.little);
      }
      if (dataType != 0x03) continue; // not a string (file path)
      final path = values[data];
      final name = keys[keyIndex];
      if (path == null || name == null) continue;
      final lower = path.toLowerCase();
      if (!_bitmapExtensions.any(lower.endsWith)) continue;
      final current = best[name];
      if (current == null || score > current.$1) best[name] = (score, path);
    }
  }
}
