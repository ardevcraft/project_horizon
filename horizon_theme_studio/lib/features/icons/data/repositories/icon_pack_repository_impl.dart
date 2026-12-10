import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../domain/entities/icon_pack.dart';
import '../../domain/repositories/icon_pack_repository.dart';
import '../datasources/android_binary_xml.dart';
import '../datasources/android_resource_table.dart';

/// Reads Nova/ADW/Apex-style icon packs. `appfilter.xml` is taken from
/// `assets/` (plain text) or `res/xml/` (usually compiled binary XML), and each
/// drawable is resolved through `resources.arsc`, falling back to its
/// unshortened `res/drawable-*/name.png` path.
class IconPackRepositoryImpl implements IconPackRepository {
  const IconPackRepositoryImpl();

  static const _densityOrder = ['xxxhdpi', 'xxhdpi', 'xhdpi', 'hdpi', 'mdpi', 'nodpi'];
  static final _component = RegExp(r'ComponentInfo\{([^/}]+)/([^}]*)\}');

  @override
  IconPackContents readApk(Uint8List apkBytes) {
    final Archive apk;
    try {
      apk = ZipDecoder().decodeBytes(apkBytes);
    } on Object {
      throw const IconPackException('This file isn\'t an APK.');
    }
    final files = {for (final f in apk.files) if (f.isFile) f.name: f};

    Uint8List? read(String path) {
      final Object? content = files[path]?.content;
      if (content is! List<int>) return null;
      return content is Uint8List ? content : Uint8List.fromList(content);
    }

    String? source;
    List<XmlElementData>? items;
    for (final path in ['assets/appfilter.xml', 'res/xml/appfilter.xml']) {
      final bytes = read(path);
      if (bytes == null) continue;
      try {
        items = _parseAppFilter(bytes);
        source = path;
        break;
      } on Object {
        continue;
      }
    }
    if (items == null || source == null) {
      throw const IconPackException('No appfilter.xml found: this doesn\'t look like an icon pack.');
    }

    final arsc = read('resources.arsc');
    Map<String, String> table = const {};
    if (arsc != null) {
      try {
        table = AndroidResourceTable.bitmapPaths(arsc);
      } on Object {
        table = const {};
      }
    }

    final byPath = _bitmapsByName(files.keys);
    final entries = <IconPackEntry>[];
    final seen = <String>{};
    for (final item in items) {
      if (item.name != 'item') continue;
      final match = _component.firstMatch(item.attributes['component'] ?? '');
      final drawable = item.attributes['drawable'];
      if (match == null || drawable == null || drawable.isEmpty) continue;
      final pkg = match.group(1)!.trim();
      var activity = match.group(2)!.trim();
      if (pkg.isEmpty || pkg.startsWith(':')) continue;
      if (activity.startsWith('.')) activity = '$pkg$activity';
      final key = activity.isEmpty ? pkg : '$pkg/$activity';
      if (!seen.add(key)) continue;

      final path = table[drawable] ?? byPath[drawable];
      final bytes = path == null ? null : read(path);
      entries.add(IconPackEntry(
        packageName: pkg,
        activity: activity.isEmpty ? null : activity,
        drawable: drawable,
        image: bytes,
        extension: path?.split('.').last.toLowerCase(),
      ));
    }
    if (entries.isEmpty) throw const IconPackException('The icon pack\'s appfilter.xml has no app entries.');
    return IconPackContents(entries: entries, source: source);
  }

  List<XmlElementData> _parseAppFilter(Uint8List bytes) {
    if (AndroidBinaryXml.isBinary(bytes)) return AndroidBinaryXml.elements(bytes);
    final text = utf8.decode(bytes, allowMalformed: true);
    final attr = RegExp(r'([\w:]+)\s*=\s*"([^"]*)"');
    return [
      for (final m in RegExp(r'<(item|calendar)\b([^>]*)>').allMatches(text))
        XmlElementData(m.group(1)!, {
          for (final a in attr.allMatches(m.group(2)!)) a.group(1)!: _unescape(a.group(2)!),
        }),
    ];
  }

  /// Drawable name → path of its best-density bitmap, for APKs whose
  /// resource paths weren't shortened.
  Map<String, String> _bitmapsByName(Iterable<String> paths) {
    final best = <String, (int, String)>{};
    final pattern = RegExp(r'^res/(?:drawable|mipmap)([^/]*)/([^/]+)\.(png|webp|jpe?g)$');
    for (final p in paths) {
      final m = pattern.firstMatch(p);
      if (m == null) continue;
      final qualifiers = m.group(1)!;
      final index = _densityOrder.indexWhere(qualifiers.contains);
      final score = index < 0 ? 0 : _densityOrder.length - index;
      final name = m.group(2)!;
      final current = best[name];
      if (current == null || score > current.$1) best[name] = (score, p);
    }
    return {for (final e in best.entries) e.key: e.value.$2};
  }

  static String _unescape(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}
