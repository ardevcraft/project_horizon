import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horizon_theme_studio/features/theme/data/datasources/hztheme_archive.dart';
import 'package:horizon_theme_studio/features/theme/data/dtos/json_helpers.dart';
import 'package:horizon_theme_studio/features/theme/data/repositories/theme_package_repository_impl.dart';
import 'package:horizon_theme_studio/features/theme/domain/entities/style_config.dart';
import 'package:horizon_theme_studio/features/theme/domain/entities/theme_project.dart';
import 'package:horizon_theme_studio/features/theme/domain/repositories/theme_package_repository.dart';
import 'package:horizon_theme_studio/features/theme/domain/usecases/validate_theme.dart';

/// A real 1×1 transparent PNG.
final png = Uint8List.fromList(base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
));
final ttf = Uint8List.fromList([0, 1, 0, 0, 0, 10, 0, 128, 0, 3]);

Uint8List zip(Map<String, List<int>> files) {
  final a = Archive();
  for (final e in files.entries) {
    a.addFile(ArchiveFile(e.key, e.value.length, e.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(a)!);
}

Map<String, Object?> manifestOf(Uint8List pack) {
  final files = const HzthemeArchive().read(pack);
  return jsonDecode(utf8.decode(files['theme.json']!)) as Map<String, Object?>;
}

void main() {
  const repo = ThemePackageRepositoryImpl(HzthemeArchive());

  group('wire format', () {
    test('enum names match kotlinx.serialization', () {
      expect(enumWireName(IconShape.roundedSquare), 'ROUNDED_SQUARE');
      expect(enumWireName(ClockFont.cursive), 'CURSIVE');
      expect(enumFromWire(IconShape.values, 'ROUNDED_SQUARE'), IconShape.roundedSquare);
      expect(enumFromWire(IconShape.values, 'HEXAGON'), isNull);
    });

    test('slug matches the launcher', () {
      expect(slug('  My Glass Theme! '), 'my-glass-theme');
      expect(slug('..AR.glass--'), 'ar.glass');
      expect(slug('x' * 80).length, 64);
    });
  });

  group('pack and open', () {
    final project = ThemeProject(
      id: '',
      name: 'Glass',
      author: 'AR',
      description: 'Frosted',
      icons: {
        'com.whatsapp': ThemeAsset(bytes: png, extension: 'png'),
        'com.android.chrome/com.google.android.apps.chrome.Main': ThemeAsset(bytes: png, extension: 'png'),
      },
      clockFont: ThemeAsset(bytes: ttf, extension: 'ttf'),
      style: const StyleConfig(
        iconShape: IconShape.squircle,
        blurRadius: 30,
        clock: ClockStyle(layout: ClockLayout.stacked, font: ClockFont.theme, weight: 350, scale: 2),
      ),
      wallpapers: [ThemeWallpaperItem(name: 'Dusk', image: ThemeAsset(bytes: png, extension: 'png'))],
      preview: ThemeAsset(bytes: png, extension: 'png'),
    );

    test('writes a manifest the launcher can read', () {
      final m = manifestOf(repo.pack(project));
      expect(m['format'], 1);
      expect(m['id'], 'ar.glass');
      expect(m['name'], 'Glass');
      expect((m['fonts']! as Map<String, Object?>)['clock'], 'fonts/clock.ttf');
      final style = m['style']! as Map<String, Object?>;
      expect(style['iconShape'], 'SQUIRCLE');
      expect(style.containsKey('themedIcons'), isFalse, reason: 'unset fields are left out');
      final clock = style['clock']! as Map<String, Object?>;
      expect(clock['layout'], 'STACKED');
      expect(clock['weight'], 300, reason: 'weight is normalized to hundreds');
      expect(clock['scale'], 1.4, reason: 'scale is clamped');
      final wallpapers = m['wallpapers']! as List<Object?>;
      expect(m['wallpaper'], (wallpapers.first! as Map<String, Object?>)['file']);
      final icons = m['icons']! as Map<String, Object?>;
      expect(icons.length, 2);
      expect(icons.values.toSet().length, 2, reason: 'every icon gets its own file');
    });

    test('round-trips', () {
      final back = repo.open(repo.pack(project));
      expect(back.id, 'ar.glass');
      expect(back.icons.keys, containsAll(project.icons.keys));
      expect(back.clockFont, isNotNull);
      expect(back.style.iconShape, IconShape.squircle);
      expect(back.style.clock?.layout, ClockLayout.stacked);
      expect(back.wallpapers.single.name, 'Dusk');
      expect(back.preview, isNotNull);
    });

    test('opens a theme zipped inside a folder', () {
      final bytes = zip({
        'Glass/theme.json': utf8.encode(jsonEncode({'name': 'Glass', 'icons': {'com.a.b': 'icons/a.png'}})),
        'Glass/icons/a.png': png,
        '__MACOSX/Glass/._a.png': [1, 2, 3],
      });
      final p = repo.open(bytes);
      expect(p.icons.keys, ['com.a.b']);
    });

    test('reads the legacy single wallpaper', () {
      final bytes = zip({
        'theme.json': utf8.encode(jsonEncode({'name': 'Old', 'wallpaper': 'wallpaper.png'})),
        'wallpaper.png': png,
      });
      expect(repo.open(bytes).wallpapers.single.name, 'Wallpaper');
    });

    test('rejects unsafe paths and missing manifests', () {
      expect(() => repo.open(zip({'../evil.png': png})), throwsA(isA<ThemeFormatException>()));
      expect(() => repo.open(zip({'icons/a.png': png})), throwsA(isA<ThemeFormatException>()));
      expect(() => repo.open(Uint8List.fromList([1, 2, 3])), throwsA(isA<ThemeFormatException>()));
    });

    test('rejects a newer format', () {
      final bytes = zip({'theme.json': utf8.encode(jsonEncode({'format': 2, 'name': 'Future'}))});
      expect(() => repo.open(bytes), throwsA(isA<ThemeFormatException>()));
    });
  });

  group('validation', () {
    const validate = ValidateTheme();

    test('blank name is an error', () {
      final issues = validate(const ThemeProject(id: '', name: ' '));
      expect(issues.any((i) => i.isError), isTrue);
    });

    test('bad image bytes and bad keys are reported', () {
      final issues = validate(ThemeProject(
        id: 'x',
        name: 'X',
        icons: {'not a package': ThemeAsset(bytes: Uint8List(20), extension: 'png')},
      ));
      expect(issues.where((i) => i.isError), hasLength(1));
      expect(issues.where((i) => !i.isError).any((i) => i.message.contains('package')), isTrue);
    });

    test('a complete theme is clean', () {
      final issues = validate(ThemeProject(
        id: 'ar.ok',
        name: 'OK',
        icons: {'com.whatsapp': ThemeAsset(bytes: png, extension: 'png')},
      ));
      expect(issues, isEmpty);
    });

    test('icon keys', () {
      expect(isValidIconKey('com.whatsapp'), isTrue);
      expect(isValidIconKey('com.android.chrome/com.google.android.apps.chrome.Main'), isTrue);
      expect(isValidIconKey('whatsapp'), isFalse);
    });
  });
}
