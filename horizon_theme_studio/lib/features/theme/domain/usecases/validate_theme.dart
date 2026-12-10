import 'dart:typed_data';

import '../entities/theme_project.dart';
import '../entities/validation_issue.dart';

/// Limits enforced by HorizonLauncher's importer (`ThemeRepository`).
abstract final class PackLimits {
  static const maxEntries = 4000;
  static const maxIcons = 3000;
  static const maxFileBytes = 12 * 1024 * 1024;
  static const maxTotalBytes = 96 * 1024 * 1024;
  static const maxWallpapers = 24;
  static const maxName = 60;
  static const maxAuthor = 60;
  static const maxVersion = 20;
  static const maxDescription = 300;
  static const maxWallpaperName = 40;
  static const maxKeyLength = 299;
}

final _iconKey = RegExp(
  r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+(/[A-Za-z0-9_.$]+)?$',
);

/// Whether [key] looks like `package` or `package/activity`.
bool isValidIconKey(String key) => _iconKey.hasMatch(key.trim());

/// Checks a project against what the launcher accepts. Errors would make the
/// launcher reject the pack or silently drop content; warnings mean it
/// installs, but something is trimmed or probably not what was intended.
class ValidateTheme {
  const ValidateTheme();

  List<ValidationIssue> call(ThemeProject p) {
    final issues = <ValidationIssue>[];
    void error(IssueSection s, String m) =>
        issues.add(ValidationIssue(IssueSeverity.error, s, m));
    void warn(IssueSection s, String m) =>
        issues.add(ValidationIssue(IssueSeverity.warning, s, m));

    // Details
    if (p.name.trim().isEmpty) {
      error(IssueSection.details, 'The theme needs a name.');
    } else if (p.name.trim().length > PackLimits.maxName) {
      warn(IssueSection.details, 'Name is cut to ${PackLimits.maxName} characters.');
    }
    if (p.effectiveId.isEmpty) {
      warn(IssueSection.details,
          'No id: the launcher makes a random one, so updates install as a new theme.');
    }
    if (p.author.trim().length > PackLimits.maxAuthor) {
      warn(IssueSection.details, 'Author is cut to ${PackLimits.maxAuthor} characters.');
    }
    if (p.version.trim().length > PackLimits.maxVersion) {
      warn(IssueSection.details, 'Version is cut to ${PackLimits.maxVersion} characters.');
    }
    if (p.description.trim().length > PackLimits.maxDescription) {
      warn(IssueSection.details,
          'Description is cut to ${PackLimits.maxDescription} characters.');
    }

    // Icons
    if (p.icons.length > PackLimits.maxIcons) {
      error(IssueSection.icons,
          '${p.icons.length} icons; the launcher reads only the first ${PackLimits.maxIcons}.');
    }
    final badKeys = p.icons.keys.where((k) => !isValidIconKey(k)).toList();
    if (badKeys.isNotEmpty) {
      warn(IssueSection.icons,
          '${badKeys.length} icon key(s) don\'t look like a package name: ${_sample(badKeys)}.');
    }
    final longKeys = p.icons.keys.where((k) => k.length > PackLimits.maxKeyLength);
    if (longKeys.isNotEmpty) {
      error(IssueSection.icons, '${longKeys.length} icon key(s) are too long and will be dropped.');
    }
    final badIcons = p.icons.entries
        .where((e) => !e.value.isImage || !looksLikeImage(e.value.bytes))
        .map((e) => e.key)
        .toList();
    if (badIcons.isNotEmpty) {
      error(IssueSection.icons, '${badIcons.length} icon(s) aren\'t valid PNG, WebP or JPEG: ${_sample(badIcons)}.');
    }

    // Fonts
    for (final (label, font) in [('Clock', p.clockFont), ('Label', p.labelFont)]) {
      if (font == null) continue;
      if (!font.isFont || !looksLikeFont(font.bytes)) {
        error(IssueSection.fonts, '$label font isn\'t a TTF or OTF file; the launcher will skip it.');
      }
    }

    // Wallpapers
    if (p.wallpapers.length > PackLimits.maxWallpapers) {
      error(IssueSection.wallpapers,
          '${p.wallpapers.length} wallpapers; the launcher keeps the first ${PackLimits.maxWallpapers}.');
    }
    for (final w in p.wallpapers) {
      if (!looksLikeImage(w.image.bytes)) {
        error(IssueSection.wallpapers, 'Wallpaper "${w.name}" isn\'t a valid image.');
      }
      if (w.name.trim().length > PackLimits.maxWallpaperName) {
        warn(IssueSection.wallpapers,
            'Wallpaper name "${w.name}" is cut to ${PackLimits.maxWallpaperName} characters.');
      }
    }
    if (p.preview != null && !looksLikeImage(p.preview!.bytes)) {
      error(IssueSection.wallpapers, 'The gallery preview isn\'t a valid image.');
    }

    // Sizes, as the launcher counts them while unzipping.
    final files = <(String, int)>[
      for (final e in p.icons.entries) (e.key, e.value.bytes.length),
      if (p.clockFont != null) ('Clock font', p.clockFont!.bytes.length),
      if (p.labelFont != null) ('Label font', p.labelFont!.bytes.length),
      for (final w in p.wallpapers) ...[
        ('Wallpaper "${w.name}"', w.image.bytes.length),
        if (w.thumb != null) ('Thumbnail of "${w.name}"', w.thumb!.bytes.length),
      ],
      if (p.preview != null) ('Preview', p.preview!.bytes.length),
    ];
    for (final (name, size) in files) {
      if (size > PackLimits.maxFileBytes) {
        error(_sectionFor(name, p), '$name is ${formatBytes(size)}; the limit per file is 12 MB.');
      }
    }
    final total = files.fold<int>(0, (sum, f) => sum + f.$2);
    if (total > PackLimits.maxTotalBytes) {
      error(IssueSection.details, 'The pack is ${formatBytes(total)}; the limit is 96 MB.');
    }
    if (files.length + 1 > PackLimits.maxEntries) {
      error(IssueSection.icons, 'Too many files (${files.length + 1}); the limit is ${PackLimits.maxEntries}.');
    }

    if (p.icons.isEmpty &&
        p.style.isEmpty &&
        p.wallpapers.isEmpty &&
        p.clockFont == null &&
        p.labelFont == null) {
      warn(IssueSection.details, 'This theme doesn\'t change anything yet.');
    }
    return issues;
  }

  IssueSection _sectionFor(String name, ThemeProject p) {
    if (p.icons.containsKey(name)) return IssueSection.icons;
    if (name.endsWith('font')) return IssueSection.fonts;
    return IssueSection.wallpapers;
  }

  static String _sample(List<String> items) {
    final shown = items.take(3).join(', ');
    return items.length > 3 ? '$shown…' : shown;
  }
}

/// Checks the file signature, not just the extension.
bool looksLikeImage(Uint8List b) {
  if (b.length < 12) return false;
  final png = b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47;
  final jpeg = b[0] == 0xFF && b[1] == 0xD8;
  final webp = b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 &&
      b[8] == 0x57 && b[9] == 0x45 && b[10] == 0x42 && b[11] == 0x50;
  return png || jpeg || webp;
}

/// TrueType (`00 01 00 00` / `true`) or OpenType (`OTTO`) signature.
bool looksLikeFont(Uint8List b) {
  if (b.length < 4) return false;
  final tag = String.fromCharCodes(b.sublist(0, 4));
  final trueType = b[0] == 0 && b[1] == 1 && b[2] == 0 && b[3] == 0;
  return trueType || tag == 'OTTO' || tag == 'true';
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
