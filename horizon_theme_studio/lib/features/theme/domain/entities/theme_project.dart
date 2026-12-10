import 'dart:typed_data';

import 'style_config.dart';

/// A file that ends up inside the pack: an icon, font, wallpaper or preview.
class ThemeAsset {
  const ThemeAsset({required this.bytes, required this.extension});

  final Uint8List bytes;

  /// Lower-case, without the dot: `png`, `webp`, `jpg`, `ttf`…
  final String extension;

  static const imageExtensions = {'png', 'webp', 'jpg', 'jpeg'};
  static const fontExtensions = {'ttf', 'otf'};

  bool get isImage => imageExtensions.contains(extension);
  bool get isFont => fontExtensions.contains(extension);

  /// Builds an asset from a file name, or `null` for a type packs can't hold.
  static ThemeAsset? fromFile(String fileName, Uint8List bytes) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0) return null;
    final ext = fileName.substring(dot + 1).toLowerCase();
    if (!imageExtensions.contains(ext) && !fontExtensions.contains(ext)) {
      return null;
    }
    return ThemeAsset(bytes: bytes, extension: ext);
  }
}

class ThemeWallpaperItem {
  const ThemeWallpaperItem({required this.name, required this.image, this.thumb});

  final String name;
  final ThemeAsset image;

  /// Small image (about 360×800) for the launcher's wallpaper picker.
  final ThemeAsset? thumb;

  ThemeWallpaperItem copyWith({String? name, ThemeAsset? thumb}) =>
      ThemeWallpaperItem(name: name ?? this.name, image: image, thumb: thumb ?? this.thumb);
}

/// The theme being edited. It holds the actual file bytes, so a project is
/// always one save away from a complete `.hztheme`.
class ThemeProject {
  const ThemeProject({
    required this.id,
    required this.name,
    this.author = '',
    this.version = '1.0',
    this.description = '',
    this.icons = const {},
    this.clockFont,
    this.labelFont,
    this.style = const StyleConfig(),
    this.wallpapers = const [],
    this.preview,
  });

  factory ThemeProject.blank({String author = ''}) => ThemeProject(
        id: '',
        name: 'Untitled theme',
        author: author,
      );

  /// Stable id. Installing a pack with the same id replaces the old version.
  final String id;
  final String name;
  final String author;
  final String version;
  final String description;

  /// Icon key (`package` or `package/activity`) → artwork.
  final Map<String, ThemeAsset> icons;
  final ThemeAsset? clockFont;
  final ThemeAsset? labelFont;
  final StyleConfig style;
  final List<ThemeWallpaperItem> wallpapers;

  /// Portrait screenshot-style image for the launcher's theme gallery.
  final ThemeAsset? preview;

  /// The id the pack is written with: [id], or one derived from author + name.
  String get effectiveId {
    final explicit = slug(id);
    if (explicit.isNotEmpty) return explicit;
    final base = slug(name);
    final owner = slug(author);
    if (base.isEmpty) return '';
    return owner.isEmpty ? base : '$owner.$base';
  }

  ThemeProject copyWith({
    String? id,
    String? name,
    String? author,
    String? version,
    String? description,
    Map<String, ThemeAsset>? icons,
    ThemeAsset? Function()? clockFont,
    ThemeAsset? Function()? labelFont,
    StyleConfig? style,
    List<ThemeWallpaperItem>? wallpapers,
    ThemeAsset? Function()? preview,
  }) {
    return ThemeProject(
      id: id ?? this.id,
      name: name ?? this.name,
      author: author ?? this.author,
      version: version ?? this.version,
      description: description ?? this.description,
      icons: icons ?? this.icons,
      clockFont: clockFont != null ? clockFont() : this.clockFont,
      labelFont: labelFont != null ? labelFont() : this.labelFont,
      style: style ?? this.style,
      wallpapers: wallpapers ?? this.wallpapers,
      preview: preview != null ? preview() : this.preview,
    );
  }
}

/// Same rules as the launcher's `ThemeRepository.slug`: lower-case letters,
/// digits, dots, dashes and underscores, at most 64 characters.
String slug(String value) {
  var s = value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9._-]+'), '-');
  s = s.replaceAll(RegExp(r'^[-.]+|[-.]+$'), '');
  return s.length > 64 ? s.substring(0, 64) : s;
}
