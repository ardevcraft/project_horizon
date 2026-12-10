import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../domain/repositories/theme_package_repository.dart';
import '../dtos/theme_manifest_dto.dart';

/// Zip encoding for `.hztheme` packs, with the same safety rules as the
/// launcher: no absolute or `..` paths, macOS resource forks and hidden files
/// skipped, `theme.json` at the root or inside one top-level folder.
class HzthemeArchive {
  const HzthemeArchive();

  /// Returns pack-relative path → bytes, rooted at the folder holding
  /// `theme.json`.
  Map<String, Uint8List> read(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } on Object {
      throw const ThemeFormatException('This file isn\'t a zip, so it can\'t be a .hztheme.');
    }

    final files = <String, Uint8List>{};
    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      final name = entry.name;
      if (!isSafeEntryName(name)) {
        throw ThemeFormatException('Unsafe file name in theme: $name');
      }
      final base = name.split('/').last;
      if (name.startsWith('__MACOSX/') || base.startsWith('.')) continue;
      final Object? content = entry.content;
      if (content is! List<int>) continue;
      files[name] = content is Uint8List ? content : Uint8List.fromList(content);
    }

    const manifest = ThemeManifestDto.fileName;
    if (files.containsKey(manifest)) return files;
    final roots = files.keys
        .where((k) => k.contains('/'))
        .map((k) => k.substring(0, k.indexOf('/')))
        .toSet();
    if (roots.length == 1 && files.containsKey('${roots.single}/$manifest')) {
      final prefix = '${roots.single}/';
      return {
        for (final e in files.entries)
          if (e.key.startsWith(prefix)) e.key.substring(prefix.length): e.value,
      };
    }
    throw const ThemeFormatException('This file has no theme.json.');
  }

  /// Writes [files] (path → bytes) as a zip. Every entry is deflated: the
  /// launcher reads packs with `ZipInputStream`, which can't handle stored
  /// entries written with data descriptors.
  Uint8List write(Map<String, Uint8List> files) {
    final archive = Archive();
    for (final e in files.entries) {
      archive.addFile(ArchiveFile(e.key, e.value.length, e.value));
    }
    final out = ZipEncoder().encode(archive);
    if (out == null) throw const ThemeFormatException('Couldn\'t write the zip.');
    return Uint8List.fromList(out);
  }
}

/// Same checks as the launcher's `isSafeName`.
bool isSafeEntryName(String name) {
  if (name.isEmpty || name.length > 240) return false;
  if (name.startsWith('/') || name.contains(r'\') || name.contains('\u0000')) return false;
  if (name.length > 1 && name[1] == ':') return false;
  return !name.split('/').any((s) => s == '..' || s == '.');
}
