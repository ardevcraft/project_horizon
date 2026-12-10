/// Look-and-feel settings a theme carries, mirroring the launcher's
/// `StyleConfig`. Every field is optional: `null` means the theme leaves the
/// user's own setting alone.
library;

enum IconShape {
  system('System'),
  circle('Circle'),
  squircle('Squircle'),
  roundedSquare('Rounded'),
  teardrop('Teardrop');

  const IconShape(this.label);
  final String label;
}

/// The launcher's light/dark preference. Named to avoid clashing with
/// Flutter's own `ThemeMode`.
enum LauncherThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  const LauncherThemeMode(this.label);
  final String label;
}

enum ClockLayout {
  classic('Classic'),
  stacked('Stacked'),
  side('Side'),
  minimal('Minimal');

  const ClockLayout(this.label);
  final String label;
}

enum ClockFont {
  sans('Sans'),
  condensed('Condensed'),
  serif('Serif'),
  mono('Mono'),
  casual('Casual'),
  cursive('Script'),
  theme('Theme font');

  const ClockFont(this.label);
  final String label;
}

enum ClockAnimation {
  none('None'),
  fade('Fade'),
  slide('Slide'),
  scale('Scale');

  const ClockAnimation(this.label);
  final String label;
}

enum ClockAlignment {
  start('Start'),
  center('Center'),
  end('End');

  const ClockAlignment(this.label);
  final String label;
}

const Object _unset = Object();

/// Ranges the launcher's own settings sliders allow.
abstract final class StyleLimits {
  static const int minIconSize = 70;
  static const int maxIconSize = 130;
  static const int minBlur = 8;
  static const int maxBlur = 60;
  static const double minClockScale = 0.6;
  static const double maxClockScale = 1.4;
}

class ClockStyle {
  const ClockStyle({
    this.layout = ClockLayout.classic,
    this.font = ClockFont.sans,
    this.weight = 300,
    this.scale = 1,
    this.color = 0xFFFFFFFF,
    this.useAccent = false,
    this.alignment = ClockAlignment.center,
    this.showDate = true,
    this.showSeconds = false,
    this.use24h,
    this.animation = ClockAnimation.fade,
    this.shadow = true,
  });

  final ClockLayout layout;
  final ClockFont font;

  /// 100 (thin) to 900 (black), in steps of 100.
  final int weight;

  /// Multiplier on the size that fits the widget, 0.6–1.4.
  final double scale;

  /// ARGB.
  final int color;
  final bool useAccent;
  final ClockAlignment alignment;
  final bool showDate;
  final bool showSeconds;

  /// `null` follows the phone's 12/24-hour setting.
  final bool? use24h;
  final ClockAnimation animation;
  final bool shadow;

  static const List<int> swatches = [
    0xFFFFFFFF, 0xFFF2F2F7, 0xFFFFD60A, 0xFFFF9F0A, 0xFFFF6B6B, //
    0xFFBF5AF2, 0xFF64D2FF, 0xFF30D158, 0xFF1C1C1E,
  ];

  /// Same clamping the launcher applies on import.
  ClockStyle normalized() => copyWith(
        weight: ((weight ~/ 100) * 100).clamp(100, 900),
        scale: scale.clamp(StyleLimits.minClockScale, StyleLimits.maxClockScale),
      );

  ClockStyle copyWith({
    ClockLayout? layout,
    ClockFont? font,
    int? weight,
    double? scale,
    int? color,
    bool? useAccent,
    ClockAlignment? alignment,
    bool? showDate,
    bool? showSeconds,
    Object? use24h = _unset,
    ClockAnimation? animation,
    bool? shadow,
  }) {
    return ClockStyle(
      layout: layout ?? this.layout,
      font: font ?? this.font,
      weight: weight ?? this.weight,
      scale: scale ?? this.scale,
      color: color ?? this.color,
      useAccent: useAccent ?? this.useAccent,
      alignment: alignment ?? this.alignment,
      showDate: showDate ?? this.showDate,
      showSeconds: showSeconds ?? this.showSeconds,
      use24h: identical(use24h, _unset) ? this.use24h : use24h as bool?,
      animation: animation ?? this.animation,
      shadow: shadow ?? this.shadow,
    );
  }
}

class StyleConfig {
  const StyleConfig({
    this.iconShape,
    this.iconSizePercent,
    this.themedIcons,
    this.showLabels,
    this.showDockBackground,
    this.drawerOpacity,
    this.blurHome,
    this.blurDrawer,
    this.blurRadius,
    this.themeMode,
    this.clock,
  });

  final IconShape? iconShape;
  final int? iconSizePercent;
  final bool? themedIcons;
  final bool? showLabels;
  final bool? showDockBackground;

  /// 0–100.
  final int? drawerOpacity;
  final bool? blurHome;
  final bool? blurDrawer;

  /// Blur strength in dp, 8–60.
  final int? blurRadius;
  final LauncherThemeMode? themeMode;
  final ClockStyle? clock;

  /// Whether the theme sets anything at all.
  bool get isEmpty =>
      iconShape == null &&
      iconSizePercent == null &&
      themedIcons == null &&
      showLabels == null &&
      showDockBackground == null &&
      drawerOpacity == null &&
      blurHome == null &&
      blurDrawer == null &&
      blurRadius == null &&
      themeMode == null &&
      clock == null;

  /// Pass `null` explicitly to make a field "leave the user's setting".
  StyleConfig copyWith({
    Object? iconShape = _unset,
    Object? iconSizePercent = _unset,
    Object? themedIcons = _unset,
    Object? showLabels = _unset,
    Object? showDockBackground = _unset,
    Object? drawerOpacity = _unset,
    Object? blurHome = _unset,
    Object? blurDrawer = _unset,
    Object? blurRadius = _unset,
    Object? themeMode = _unset,
    Object? clock = _unset,
  }) {
    T? pick<T>(Object? next, T? current) =>
        identical(next, _unset) ? current : next as T?;
    return StyleConfig(
      iconShape: pick(iconShape, this.iconShape),
      iconSizePercent: pick(iconSizePercent, this.iconSizePercent),
      themedIcons: pick(themedIcons, this.themedIcons),
      showLabels: pick(showLabels, this.showLabels),
      showDockBackground: pick(showDockBackground, this.showDockBackground),
      drawerOpacity: pick(drawerOpacity, this.drawerOpacity),
      blurHome: pick(blurHome, this.blurHome),
      blurDrawer: pick(blurDrawer, this.blurDrawer),
      blurRadius: pick(blurRadius, this.blurRadius),
      themeMode: pick(themeMode, this.themeMode),
      clock: pick(clock, this.clock),
    );
  }
}
