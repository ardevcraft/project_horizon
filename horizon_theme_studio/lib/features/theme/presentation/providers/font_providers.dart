import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/style_config.dart';
import '../../domain/entities/theme_project.dart';
import 'studio_document_notifier.dart';

/// Font families registered for the theme's own font files.
class ThemeFontFamilies {
  const ThemeFontFamilies({this.clock, this.labels});
  final String? clock;
  final String? labels;
}

final _registered = <ThemeAsset, String>{};

Future<String?> _register(ThemeAsset? font, String prefix) async {
  if (font == null || !font.isFont) return null;
  final known = _registered[font];
  if (known != null) return known;
  final family = '$prefix-${identityHashCode(font)}';
  try {
    final loader = FontLoader(family)..addFont(Future.value(ByteData.sublistView(font.bytes)));
    await loader.load();
  } on Object {
    return null;
  }
  return _registered[font] = family;
}

/// Loads the clock and label fonts so previews can render with them.
final themeFontFamiliesProvider = FutureProvider<ThemeFontFamilies>((ref) async {
  final (clock, labels) = ref.watch(
    studioDocumentProvider.select((d) => (d.project.clockFont, d.project.labelFont)),
  );
  return ThemeFontFamilies(
    clock: await _register(clock, 'hz-clock'),
    labels: await _register(labels, 'hz-labels'),
  );
});

/// Desktop and Android names for the launcher's system clock fonts.
List<String> clockFontFallback(ClockFont font) => switch (font) {
      ClockFont.sans || ClockFont.theme => const [],
      ClockFont.condensed => const ['Roboto Condensed', 'Arial Narrow', 'sans-serif-condensed'],
      ClockFont.serif => const ['Georgia', 'Times New Roman', 'Noto Serif', 'serif'],
      ClockFont.mono => const ['Menlo', 'Consolas', 'DejaVu Sans Mono', 'monospace'],
      ClockFont.casual => const ['Comic Sans MS', 'Chalkboard SE', 'casual'],
      ClockFont.cursive => const ['Snell Roundhand', 'Brush Script MT', 'Dancing Script', 'cursive'],
    };
