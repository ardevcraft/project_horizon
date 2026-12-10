import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../theme/domain/entities/style_config.dart';
import '../../../theme/presentation/widgets/icon_shape.dart';

enum GlyphKind {
  initials('Initials'),
  text('Text'),
  symbol('Symbol'),
  appIcon('App\'s icon');

  const GlyphKind(this.label);
  final String label;
}

/// Settings for generated icons.
class GeneratedIconStyle {
  const GeneratedIconStyle({
    this.shape = IconShape.squircle,
    this.background = 0xFF1AA6C1,
    this.background2,
    this.foreground = 0xFFFFFFFF,
    this.glyph = GlyphKind.initials,
    this.text = '',
    this.symbol = Icons.star_rounded,
    this.glyphScale = 1,
  });

  /// `system` means a full square with no mask.
  final IconShape shape;
  final int background;

  /// Second gradient color; `null` is a solid background.
  final int? background2;
  final int foreground;
  final GlyphKind glyph;
  final String text;
  final IconData symbol;

  /// 0.5–1.5 around a sensible default size.
  final double glyphScale;

  GeneratedIconStyle copyWith({
    IconShape? shape,
    int? background,
    int? Function()? background2,
    int? foreground,
    GlyphKind? glyph,
    String? text,
    IconData? symbol,
    double? glyphScale,
  }) {
    return GeneratedIconStyle(
      shape: shape ?? this.shape,
      background: background ?? this.background,
      background2: background2 != null ? background2() : this.background2,
      foreground: foreground ?? this.foreground,
      glyph: glyph ?? this.glyph,
      text: text ?? this.text,
      symbol: symbol ?? this.symbol,
      glyphScale: glyphScale ?? this.glyphScale,
    );
  }
}

/// Symbols offered by the generator.
const generatorSymbols = <IconData>[
  Icons.star_rounded, Icons.favorite_rounded, Icons.bolt_rounded, Icons.home_rounded, //
  Icons.chat_bubble_rounded, Icons.call_rounded, Icons.mail_rounded, Icons.camera_alt_rounded,
  Icons.photo_rounded, Icons.music_note_rounded, Icons.play_arrow_rounded, Icons.headphones_rounded,
  Icons.settings_rounded, Icons.map_rounded, Icons.calendar_month_rounded, Icons.schedule_rounded,
  Icons.shopping_bag_rounded, Icons.account_balance_wallet_rounded, Icons.cloud_rounded, Icons.folder_rounded,
  Icons.public_rounded, Icons.sports_esports_rounded, Icons.edit_rounded, Icons.calculate_rounded,
  Icons.wb_sunny_rounded, Icons.local_cafe_rounded, Icons.restaurant_rounded, Icons.directions_car_rounded,
  Icons.flight_rounded, Icons.fitness_center_rounded, Icons.school_rounded, Icons.work_rounded,
  Icons.lock_rounded, Icons.search_rounded, Icons.notifications_rounded, Icons.videocam_rounded,
];

String initialsOf(String label) {
  final words = label.trim().split(RegExp(r'[\s_\-.]+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '?';
  final first = words.first.characters.first;
  final second = words.length > 1 ? words[1].characters.first : '';
  return (first + second).toUpperCase();
}

/// Paints an icon into a [size]×[size] PNG.
Future<Uint8List> renderGeneratedIcon(
  GeneratedIconStyle s, {
  required String label,
  Uint8List? appIcon,
  int size = 256,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final box = Size.square(size.toDouble());
  final path = iconShapePath(s.shape, box) ?? (Path()..addRect(Offset.zero & box));
  final fill = Paint()..isAntiAlias = true;
  if (s.background2 != null) {
    fill.shader = ui.Gradient.linear(Offset.zero, Offset(box.width, box.height), [Color(s.background), Color(s.background2!)]);
  } else {
    fill.color = Color(s.background);
  }
  canvas.drawPath(path, fill);
  canvas.save();
  canvas.clipPath(path);

  final fg = Color(s.foreground);
  void drawText(String text, TextStyle style) {
    final painter = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)
      ..layout(maxWidth: box.width);
    painter.paint(canvas, Offset((box.width - painter.width) / 2, (box.height - painter.height) / 2));
    painter.dispose();
  }

  switch (s.glyph) {
    case GlyphKind.initials || GlyphKind.text:
      final text = s.glyph == GlyphKind.initials ? initialsOf(label) : (s.text.isEmpty ? initialsOf(label) : s.text);
      final factor = text.characters.length <= 1 ? 0.5 : (text.characters.length == 2 ? 0.4 : 0.28);
      drawText(text, TextStyle(color: fg, fontSize: size * factor * s.glyphScale, fontWeight: FontWeight.w600, height: 1));
    case GlyphKind.symbol:
      drawText(
        String.fromCharCode(s.symbol.codePoint),
        TextStyle(
          color: fg,
          fontSize: size * 0.55 * s.glyphScale,
          fontFamily: s.symbol.fontFamily,
          package: s.symbol.fontPackage,
          height: 1,
        ),
      );
    case GlyphKind.appIcon:
      final bytes = appIcon;
      if (bytes != null) {
        final side = (size * 0.72 * s.glyphScale).round().clamp(8, size);
        final codec = await ui.instantiateImageCodec(bytes, targetWidth: side, targetHeight: side);
        final frame = await codec.getNextFrame();
        final offset = (size - side) / 2;
        canvas.drawImage(frame.image, Offset(offset, offset), Paint()..filterQuality = FilterQuality.high);
        frame.image.dispose();
        codec.dispose();
      } else {
        drawText(initialsOf(label), TextStyle(color: fg, fontSize: size * 0.4 * s.glyphScale, fontWeight: FontWeight.w600));
      }
  }
  canvas.restore();

  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}
