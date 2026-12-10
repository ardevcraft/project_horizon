import 'dart:convert';
import 'dart:typed_data';

import '../../domain/entities/style_config.dart';
import '../../domain/entities/theme_project.dart';
import '../../domain/repositories/theme_package_repository.dart';
import '../../domain/usecases/validate_theme.dart';
import '../datasources/hztheme_archive.dart';
import '../dtos/json_helpers.dart';
import '../dtos/theme_manifest_dto.dart';

class ThemePackageRepositoryImpl implements ThemePackageRepository {
  const ThemePackageRepositoryImpl(this.archive);

  final HzthemeArchive archive;

  @override
  ThemeProject open(Uint8List bytes) {
    final files = archive.read(bytes);
    final ThemeManifestDto manifest;
    try {
      final decoded = jsonDecode(utf8.decode(files[ThemeManifestDto.fileName]!));
      final json = asJsonOrNull(decoded);
      if (json == null) throw const FormatException('not an object');
      manifest = ThemeManifestDto.fromJson(json);
    } on FormatException catch (e) {
      throw ThemeFormatException('theme.json isn\'t valid JSON (${e.message}).');
    }
    if (manifest.format > ThemeManifestDto.currentFormat) {
      throw const ThemeFormatException(
        'This theme uses a newer format than this version of the studio understands.',
      );
    }

    ThemeAsset? asset(String? path, {bool font = false}) {
      if (path == null) return null;
      final data = files[path];
      if (data == null) return null;
      final a = ThemeAsset.fromFile(path, data);
      if (a == null) return null;
      return (font ? a.isFont : a.isImage) ? a : null;
    }

    final wallpapers = <ThemeWallpaperItem>[];
    final listed = manifest.wallpapers.map((w) => w.file).toSet();
    final legacy = manifest.wallpaper;
    if (legacy != null && !listed.contains(legacy)) {
      final image = asset(legacy);
      if (image != null) wallpapers.add(ThemeWallpaperItem(name: 'Wallpaper', image: image));
    }
    for (final w in manifest.wallpapers) {
      final image = asset(w.file);
      if (image == null) continue;
      wallpapers.add(ThemeWallpaperItem(
        name: w.name.isEmpty ? 'Wallpaper ${wallpapers.length + 1}' : w.name,
        image: image,
        thumb: asset(w.thumb),
      ));
    }

    return ThemeProject(
      id: manifest.id,
      name: manifest.name.trim().isEmpty ? 'Untitled theme' : manifest.name,
      author: manifest.author,
      version: manifest.version,
      description: manifest.description,
      icons: {
        for (final e in manifest.icons.entries)
          if (asset(e.value) case final ThemeAsset a) e.key.trim(): a,
      },
      clockFont: asset(manifest.clockFont, font: true),
      labelFont: asset(manifest.labelFont, font: true),
      style: manifest.style ?? const StyleConfig(),
      wallpapers: wallpapers,
      preview: asset(manifest.preview),
    );
  }

  @override
  Uint8List pack(ThemeProject p) {
    final files = <String, Uint8List>{};
    final used = <String>{};

    String place(String dir, String base, ThemeAsset a) {
      final stem = slug(base).isEmpty ? 'file' : slug(base);
      var path = '$dir$stem.${a.extension}';
      var n = 2;
      while (!used.add(path)) {
        path = '$dir$stem-${n++}.${a.extension}';
      }
      files[path] = a.bytes;
      return path;
    }

    final icons = <String, String>{
      for (final e in p.icons.entries) e.key.trim(): place('icons/', e.key, e.value),
    };
    final clockFont = p.clockFont == null ? null : place('fonts/', 'clock', p.clockFont!);
    final labelFont = p.labelFont == null ? null : place('fonts/', 'labels', p.labelFont!);

    final wallpapers = <WallpaperDto>[];
    for (final (i, w) in p.wallpapers.indexed) {
      final file = place('wallpapers/', '${i + 1}-${w.name}', w.image);
      final thumb = w.thumb == null ? null : place('wallpapers/', '${i + 1}-thumb', w.thumb!);
      wallpapers.add(WallpaperDto(
        name: _cut(w.name, PackLimits.maxWallpaperName),
        file: file,
        thumb: thumb,
      ));
    }
    final preview = p.preview == null ? null : place('', 'preview', p.preview!);

    final manifest = ThemeManifestDto(
      id: p.effectiveId,
      name: _cut(p.name, PackLimits.maxName),
      author: _cut(p.author, PackLimits.maxAuthor),
      version: _cut(p.version, PackLimits.maxVersion).isEmpty
          ? '1.0'
          : _cut(p.version, PackLimits.maxVersion),
      description: _cut(p.description, PackLimits.maxDescription),
      icons: icons,
      clockFont: clockFont,
      labelFont: labelFont,
      style: p.style.isEmpty ? null : p.style,
      // Older launchers only read the single `wallpaper` field.
      wallpaper: wallpapers.isEmpty ? null : wallpapers.first.file,
      preview: preview,
      wallpapers: wallpapers,
    );
    files[ThemeManifestDto.fileName] = Uint8List.fromList(
      utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest.toJson())),
    );
    return archive.write(files);
  }

  static String _cut(String value, int max) {
    final t = value.trim();
    return t.length > max ? t.substring(0, max) : t;
  }
}
