import '../../domain/entities/style_config.dart';
import 'json_helpers.dart';

/// `style` object of `theme.json`. Only fields that are set are written, so
/// a theme never overrides a setting it doesn't mean to.
class StyleConfigDto {
  const StyleConfigDto(this.style);

  final StyleConfig style;

  factory StyleConfigDto.fromJson(Json json) {
    final clock = asJsonOrNull(json['clock']);
    return StyleConfigDto(StyleConfig(
      iconShape: enumFromWire(IconShape.values, json['iconShape']),
      iconSizePercent: asIntOrNull(json['iconSizePercent']),
      themedIcons: asBoolOrNull(json['themedIcons']),
      showLabels: asBoolOrNull(json['showLabels']),
      showDockBackground: asBoolOrNull(json['showDockBackground']),
      drawerOpacity: asIntOrNull(json['drawerOpacity']),
      blurHome: asBoolOrNull(json['blurHome']),
      blurDrawer: asBoolOrNull(json['blurDrawer']),
      blurRadius: asIntOrNull(json['blurRadius']),
      themeMode: enumFromWire(LauncherThemeMode.values, json['themeMode']),
      clock: clock == null ? null : ClockStyleDto.fromJson(clock).clock,
    ));
  }

  StyleConfig toDomain() => style;

  Json toJson() {
    final s = style;
    return {
      if (s.iconShape != null) 'iconShape': enumWireName(s.iconShape!),
      if (s.iconSizePercent != null) 'iconSizePercent': s.iconSizePercent,
      if (s.themedIcons != null) 'themedIcons': s.themedIcons,
      if (s.showLabels != null) 'showLabels': s.showLabels,
      if (s.showDockBackground != null) 'showDockBackground': s.showDockBackground,
      if (s.drawerOpacity != null) 'drawerOpacity': s.drawerOpacity,
      if (s.blurHome != null) 'blurHome': s.blurHome,
      if (s.blurDrawer != null) 'blurDrawer': s.blurDrawer,
      if (s.blurRadius != null) 'blurRadius': s.blurRadius,
      if (s.themeMode != null) 'themeMode': enumWireName(s.themeMode!),
      if (s.clock != null) 'clock': ClockStyleDto(s.clock!.normalized()).toJson(),
    };
  }
}

class ClockStyleDto {
  const ClockStyleDto(this.clock);

  final ClockStyle clock;

  factory ClockStyleDto.fromJson(Json json) {
    const d = ClockStyle();
    return ClockStyleDto(ClockStyle(
      layout: enumFromWire(ClockLayout.values, json['layout']) ?? d.layout,
      font: enumFromWire(ClockFont.values, json['font']) ?? d.font,
      weight: asIntOrNull(json['weight']) ?? d.weight,
      scale: asDoubleOrNull(json['scale']) ?? d.scale,
      color: asIntOrNull(json['color']) ?? d.color,
      useAccent: asBoolOrNull(json['useAccent']) ?? d.useAccent,
      alignment: enumFromWire(ClockAlignment.values, json['alignment']) ?? d.alignment,
      showDate: asBoolOrNull(json['showDate']) ?? d.showDate,
      showSeconds: asBoolOrNull(json['showSeconds']) ?? d.showSeconds,
      use24h: asBoolOrNull(json['use24h']),
      animation: enumFromWire(ClockAnimation.values, json['animation']) ?? d.animation,
      shadow: asBoolOrNull(json['shadow']) ?? d.shadow,
    ).normalized());
  }

  Json toJson() => {
        'layout': enumWireName(clock.layout),
        'font': enumWireName(clock.font),
        'weight': clock.weight,
        // Always a JSON float, since the launcher field is a Kotlin Float.
        'scale': clock.scale.toDouble(),
        'color': clock.color,
        'useAccent': clock.useAccent,
        'alignment': enumWireName(clock.alignment),
        'showDate': clock.showDate,
        'showSeconds': clock.showSeconds,
        if (clock.use24h != null) 'use24h': clock.use24h,
        'animation': enumWireName(clock.animation),
        'shadow': clock.shadow,
      };
}
