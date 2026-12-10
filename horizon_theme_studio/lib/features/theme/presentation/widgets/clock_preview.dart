import 'package:material_ui/material_ui.dart';

import '../../domain/entities/style_config.dart';
import '../providers/font_providers.dart';

/// Draws the Horizon clock for [style], sized to the available width.
class ClockPreview extends StatelessWidget {
  const ClockPreview({
    super.key,
    required this.style,
    required this.accent,
    required this.time,
    this.themeFontFamily,
  });

  final ClockStyle style;
  final Color accent;
  final DateTime time;

  /// Family registered for the theme's clock font, used by [ClockFont.theme].
  final String? themeFontFamily;

  static const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    final use24 = style.use24h ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final hour = use24 ? time.hour : (time.hour % 12 == 0 ? 12 : time.hour % 12);
    final hh = use24 ? hour.toString().padLeft(2, '0') : '$hour';
    final mm = time.minute.toString().padLeft(2, '0');
    final ss = time.second.toString().padLeft(2, '0');
    final date = '${_weekdays[time.weekday - 1]}, ${time.day} ${_months[time.month - 1]}';

    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final color = style.useAccent ? accent : Color(style.color);
      final weight = FontWeight.values[(style.weight ~/ 100 - 1).clamp(0, 8)];
      final family = style.font == ClockFont.theme ? themeFontFamily : null;
      final shadows = style.shadow
          ? [Shadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: w * 0.03, offset: Offset(0, w * 0.006))]
          : null;

      TextStyle big(double factor) => TextStyle(
            fontSize: w * factor * style.scale,
            fontWeight: weight,
            color: color,
            height: 1,
            fontFamily: family,
            fontFamilyFallback: clockFontFallback(style.font),
            shadows: shadows,
            fontFeatures: const [FontFeature.tabularFigures()],
          );
      final small = TextStyle(
        fontSize: w * 0.05 * style.scale.clamp(0.8, 1.2),
        fontWeight: FontWeight.w500,
        color: color,
        fontFamily: family,
        fontFamilyFallback: clockFontFallback(style.font),
        shadows: shadows,
      );
      final timeText = style.showSeconds ? '$hh:$mm:$ss' : '$hh:$mm';
      final align = switch (style.alignment) {
        ClockAlignment.start => CrossAxisAlignment.start,
        ClockAlignment.center => CrossAxisAlignment.center,
        ClockAlignment.end => CrossAxisAlignment.end,
      };
      final textAlign = switch (style.alignment) {
        ClockAlignment.start => TextAlign.start,
        ClockAlignment.center => TextAlign.center,
        ClockAlignment.end => TextAlign.end,
      };

      final Widget body = switch (style.layout) {
        ClockLayout.classic => Column(
            crossAxisAlignment: align,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (style.showDate) Text(date, style: small, textAlign: textAlign),
              Text(timeText, style: big(style.showSeconds ? 0.17 : 0.24), textAlign: textAlign),
            ],
          ),
        ClockLayout.stacked => Column(
            crossAxisAlignment: align,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(hh, style: big(0.3), textAlign: textAlign),
              Text(mm, style: big(0.3), textAlign: textAlign),
              if (style.showDate) ...[
                SizedBox(height: w * 0.02),
                Text(date, style: small, textAlign: textAlign),
              ],
            ],
          ),
        ClockLayout.side => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(timeText, style: big(style.showSeconds ? 0.13 : 0.18)),
              if (style.showDate) ...[
                SizedBox(width: w * 0.04),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_weekdays[time.weekday - 1], style: small),
                    Text('${time.day} ${_months[time.month - 1]}', style: small),
                  ],
                ),
              ],
            ],
          ),
        ClockLayout.minimal => Text(timeText, style: big(style.showSeconds ? 0.17 : 0.24), textAlign: textAlign),
      };

      return Align(
        alignment: switch (style.alignment) {
          ClockAlignment.start => AlignmentDirectional.centerStart,
          ClockAlignment.center => Alignment.center,
          ClockAlignment.end => AlignmentDirectional.centerEnd,
        },
        child: body,
      );
    });
  }
}
