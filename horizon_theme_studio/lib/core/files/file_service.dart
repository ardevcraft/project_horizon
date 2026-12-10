import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/platform_info.dart';

/// A file the user picked or dropped, already read into memory.
class PickedFile {
  const PickedFile({required this.name, required this.bytes, this.path});

  final String name;
  final Uint8List bytes;
  final String? path;
}

/// Open/save dialogs and folder reads, behind one seam so screens and tests
/// don't talk to the plugin directly.
class FileService {
  const FileService();

  /// Lets the user pick files. [extensions] filters on desktop; Android's
  /// picker can't filter by unknown extensions (like `hztheme`), so there the
  /// result is filtered after picking instead.
Future<List<PickedFile>> pick({
    required List<String> extensions,
    bool multiple = false,
    String? title,
  }) async {
    final result = await FilePicker.pickFiles(
      dialogTitle: title,
      type: isDesktop ? FileType.custom : FileType.any,
      allowedExtensions: isDesktop ? extensions : null,
    );

    if (result == null) return const [];

    final picked = <PickedFile>[];

    for (final file in result) {
      if (!_hasExtension(file.name, extensions)) continue;

      final bytes = await file.xFile.readAsBytes();

      picked.add(PickedFile(name: file.name, bytes: bytes, path: file.path));
    }

    return picked;
  }

  /// Desktop and Android: picks a folder and reads every file in it (one level
  /// deep by default) that has one of [extensions].
  Future<List<PickedFile>> pickFolder({required List<String> extensions, String? title}) async {
    final dir = await FilePicker.getDirectoryPath(dialogTitle: title);
    if (dir == null) return const [];
    return readFolder(dir, extensions: extensions);
  }

  Future<List<PickedFile>> readFolder(String dir, {required List<String> extensions, bool recursive = true}) async {
    final files = <PickedFile>[];
    await for (final entity in Directory(dir).list(recursive: recursive, followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (name.startsWith('.') || !_hasExtension(name, extensions)) continue;
      files.add(PickedFile(name: name, bytes: await entity.readAsBytes(), path: entity.path));
    }
    return files;
  }

  /// Asks where to save and writes [bytes]. Returns where it went, or `null`
  /// when the user cancelled.
  Future<String?> save({required String fileName, required Uint8List bytes, String? title}) async {
    final target = await FilePicker.saveFile(
      dialogTitle: title,
      fileName: fileName,
      bytes: bytes,
    );
    if (target == null) return null;
    // Desktop dialogs only return a path; write the file ourselves.
    if (isDesktop) await File(target.path).writeAsBytes(bytes, flush: true);
    return target.path;
  }

  static bool _hasExtension(String name, List<String> extensions) {
    final lower = name.toLowerCase();
    return extensions.any((e) => lower.endsWith('.${e.toLowerCase()}'));
  }
}

final fileServiceProvider = Provider<FileService>((ref) => const FileService());
