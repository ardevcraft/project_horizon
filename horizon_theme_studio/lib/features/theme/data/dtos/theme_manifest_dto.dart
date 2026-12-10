import '../../domain/entities/style_config.dart';
import 'json_helpers.dart';
import 'style_config_dto.dart';

/// `theme.json` at the root of a `.hztheme`, matching the launcher's
/// `HorizonThemeManifest`. Paths are relative to the zip root.
class ThemeManifestDto {
  const ThemeManifestDto({
    this.format = currentFormat,
    required this.id,
    required this.name,
    this.author = '',
    this.version = '1.0',
    this.description = '',
    this.icons = const {},
    this.clockFont,
    this.labelFont,
    this.style,
    this.wallpaper,
    this.preview,
    this.wallpapers = const [],
  });

  static const currentFormat = 1;
  static const fileName = 'theme.json';
  static const extension = 'hztheme';

  final int format;
  final String id;
  final String name;
  final String author;
  final String version;
  final String description;
  final Map<String, String> icons;
  final String? clockFont;
  final String? labelFont;
  final StyleConfig? style;

  /// Legacy single wallpaper, still read by every launcher version.
  final String? wallpaper;
  final String? preview;
  final List<WallpaperDto> wallpapers;

  factory ThemeManifestDto.fromJson(Json json) {
    final fonts = asJsonOrNull(json['fonts']) ?? const {};
    final style = asJsonOrNull(json['style']);
    final icons = asJsonOrNull(json['icons']) ?? const {};
    final wallpapers = json['wallpapers'];
    return ThemeManifestDto(
      format: asIntOrNull(json['format']) ?? currentFormat,
      id: asString(json['id']),
      name: asString(json['name']),
      author: asString(json['author']),
      version: asString(json['version'], '1.0'),
      description: asString(json['description']),
      icons: {
        for (final e in icons.entries)
          if (e.value is String) e.key: e.value as String,
      },
      clockFont: asStringOrNull(fonts['clock']),
      labelFont: asStringOrNull(fonts['labels']),
      style: style == null ? null : StyleConfigDto.fromJson(style).toDomain(),
      wallpaper: asStringOrNull(json['wallpaper']),
      preview: asStringOrNull(json['preview']),
      wallpapers: [
        if (wallpapers is List)
          for (final w in wallpapers)
            if (asJsonOrNull(w) case final Json m when m['file'] is String)
              WallpaperDto.fromJson(m),
      ],
    );
  }

  Json toJson() => {
        'format': format,
        'id': id,
        'name': name,
        if (author.isNotEmpty) 'author': author,
        'version': version,
        if (description.isNotEmpty) 'description': description,
        if (icons.isNotEmpty) 'icons': icons,
        if (clockFont != null || labelFont != null)
          'fonts': {
            if (clockFont != null) 'clock': clockFont,
            if (labelFont != null) 'labels': labelFont,
          },
        if (style != null && !style!.isEmpty) 'style': StyleConfigDto(style!).toJson(),
        if (wallpaper != null) 'wallpaper': wallpaper,
        if (preview != null) 'preview': preview,
        if (wallpapers.isNotEmpty) 'wallpapers': [for (final w in wallpapers) w.toJson()],
      };
}

class WallpaperDto {
  const WallpaperDto({this.name = '', required this.file, this.thumb});

  final String name;
  final String file;
  final String? thumb;

  factory WallpaperDto.fromJson(Json json) => WallpaperDto(
        name: asString(json['name']),
        file: asString(json['file']),
        thumb: asStringOrNull(json['thumb']),
      );

  Json toJson() => {
        if (name.isNotEmpty) 'name': name,
        'file': file,
        if (thumb != null) 'thumb': thumb,
      };
}
