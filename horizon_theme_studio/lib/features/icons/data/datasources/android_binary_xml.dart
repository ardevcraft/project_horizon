import 'dart:convert';
import 'dart:typed_data';

/// A parsed XML element: its tag name and attributes, as strings.
class XmlElementData {
  const XmlElementData(this.name, this.attributes);
  final String name;
  final Map<String, String> attributes;
}

/// Chunk types from Android's `ResourceTypes.h`.
abstract final class ResChunk {
  static const stringPool = 0x0001;
  static const table = 0x0002;
  static const xml = 0x0003;
  static const xmlStartElement = 0x0102;
  static const tablePackage = 0x0200;
  static const tableType = 0x0201;
}

/// Reads a `ResStringPool` chunk (UTF-8 or UTF-16) starting at [offset].
class ResStringPool {
  ResStringPool._(this._strings);

  final List<String> _strings;

  String? operator [](int index) => index >= 0 && index < _strings.length ? _strings[index] : null;
  int get length => _strings.length;

  static ResStringPool parse(ByteData d, int offset) {
    final headerSize = d.getUint16(offset + 2, Endian.little);
    final count = d.getUint32(offset + 8, Endian.little);
    final flags = d.getUint32(offset + 16, Endian.little);
    final stringsStart = d.getUint32(offset + 20, Endian.little);
    final utf8Pool = flags & 0x100 != 0;
    final offsetsAt = offset + headerSize;
    final strings = <String>[];
    for (var i = 0; i < count; i++) {
      final at = offset + stringsStart + d.getUint32(offsetsAt + i * 4, Endian.little);
      strings.add(utf8Pool ? _readUtf8(d, at) : _readUtf16(d, at));
    }
    return ResStringPool._(strings);
  }

  static String _readUtf8(ByteData d, int at) {
    var p = at;
    // UTF-16 length (skipped), then UTF-8 byte length; each 1 or 2 bytes.
    p += (d.getUint8(p) & 0x80) != 0 ? 2 : 1;
    var len = d.getUint8(p);
    if (len & 0x80 != 0) {
      len = ((len & 0x7F) << 8) | d.getUint8(p + 1);
      p += 2;
    } else {
      p += 1;
    }
    return utf8.decode(d.buffer.asUint8List(d.offsetInBytes + p, len), allowMalformed: true);
  }

  static String _readUtf16(ByteData d, int at) {
    var p = at;
    var len = d.getUint16(p, Endian.little);
    if (len & 0x8000 != 0) {
      len = ((len & 0x7FFF) << 16) | d.getUint16(p + 2, Endian.little);
      p += 4;
    } else {
      p += 2;
    }
    final units = List<int>.generate(len, (i) => d.getUint16(p + i * 2, Endian.little));
    return String.fromCharCodes(units);
  }
}

/// Minimal reader for Android's compiled ("binary") XML, as found in APKs.
/// Only element names and attribute values are extracted, which is all an
/// `appfilter.xml` needs.
abstract final class AndroidBinaryXml {
  static bool isBinary(Uint8List bytes) =>
      bytes.length >= 8 && bytes[0] == 0x03 && bytes[1] == 0x00;

  static List<XmlElementData> elements(Uint8List bytes) {
    final d = ByteData.sublistView(bytes);
    if (d.getUint16(0, Endian.little) != ResChunk.xml) {
      throw const FormatException('Not a binary XML file');
    }
    final total = d.getUint32(4, Endian.little).clamp(0, bytes.length);
    var offset = d.getUint16(2, Endian.little);
    ResStringPool? pool;
    final out = <XmlElementData>[];

    while (offset + 8 <= total) {
      final type = d.getUint16(offset, Endian.little);
      final headerSize = d.getUint16(offset + 2, Endian.little);
      final size = d.getUint32(offset + 4, Endian.little);
      if (size < 8 || offset + size > total) break;

      if (type == ResChunk.stringPool) {
        pool = ResStringPool.parse(d, offset);
      } else if (type == ResChunk.xmlStartElement && pool != null) {
        final ext = offset + headerSize;
        final name = pool[d.getUint32(ext + 4, Endian.little)] ?? '';
        final attrStart = d.getUint16(ext + 8, Endian.little);
        final attrSize = d.getUint16(ext + 10, Endian.little);
        final attrCount = d.getUint16(ext + 12, Endian.little);
        final attrs = <String, String>{};
        for (var i = 0; i < attrCount; i++) {
          final a = ext + attrStart + i * attrSize;
          final attrName = pool[d.getUint32(a + 4, Endian.little)];
          if (attrName == null) continue;
          final raw = d.getUint32(a + 8, Endian.little);
          final dataType = d.getUint8(a + 15);
          final data = d.getUint32(a + 16, Endian.little);
          final value = raw != 0xFFFFFFFF
              ? pool[raw]
              : dataType == 0x03
                  ? pool[data]
                  : '@0x${data.toRadixString(16)}';
          if (value != null) attrs[attrName] = value;
        }
        out.add(XmlElementData(name, attrs));
      }
      offset += size;
    }
    return out;
  }
}
