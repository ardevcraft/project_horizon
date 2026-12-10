// import 'package:flutter/widgets.dart';

// /// HorizonLauncher's accent, so the studio feels like part of the same family.
// const horizonTeal = Color(0xFF1AA6C1);

// /// Compact, deterministic spacing tokens.
// abstract final class Gap {
//   static const xxs = 2.0;
//   static const xs = 4.0;
//   static const s = 8.0;
//   static const m = 12.0;
//   static const l = 16.0;
//   static const xl = 24.0;
// }

// /// Crisp radii—tightened for desktop/pro-tool density.
// abstract final class RadiusToken {
//   static const xs = BorderRadius.all(Radius.circular(4));
//   static const s = BorderRadius.all(Radius.circular(6));
//   static const m = BorderRadius.all(Radius.circular(8));
//   static const l = BorderRadius.all(Radius.circular(10));
// }

// /// Solid matte color tokens (no seed-generated pastel mud).
// final class StudioPalette {
//   const StudioPalette({
//     required this.brightness,
//     required this.accent,
//     required this.accentSubtle,
//     required this.canvas,
//     required this.surface,
//     required this.surfaceElevated,
//     required this.surfaceHover,
//     required this.border,
//     required this.borderStrong,
//     required this.textPrimary,
//     required this.textSecondary,
//     required this.textMuted,
//     required this.danger,
//   });

//   final Brightness brightness;
//   final Color accent;
//   final Color accentSubtle;
//   final Color canvas;
//   final Color surface;
//   final Color surfaceElevated;
//   final Color surfaceHover;
//   final Color border;
//   final Color borderStrong;
//   final Color textPrimary;
//   final Color textSecondary;
//   final Color textMuted;
//   final Color danger;

//   static const dark = StudioPalette(
//     brightness: Brightness.dark,
//     accent: horizonTeal,
//     accentSubtle: Color(0x221AA6C1),
//     canvas: Color(0xFF0B0D0F), // Deep matte obsidian
//     surface: Color(0xFF121519), // Primary card/panel surface
//     surfaceElevated: Color(0xFF181C22), // Popovers / active inputs
//     surfaceHover: Color(0xFF1E232B), // Row hover state
//     border: Color(0xFF232830), // 1px hairline separator
//     borderStrong: Color(0xFF343B46), // Focused / active border
//     textPrimary: Color(0xFFF2F4F7),
//     textSecondary: Color(0xFFA0A8B4),
//     textMuted: Color(0xFF636C78),
//     danger: Color(0xFFE5484D),
//   );

//   static const light = StudioPalette(
//     brightness: Brightness.light,
//     accent: horizonTeal,
//     accentSubtle: Color(0x181AA6C1),
//     canvas: Color(0xFFF6F7F9), // Cool architectural off-white
//     surface: Color(0xFFFFFFFF), // Pure crisp panel
//     surfaceElevated: Color(0xFFF0F2F5), // Recessed input / well
//     surfaceHover: Color(0xFFEAECEF),
//     border: Color(0xFFE1E4E8),
//     borderStrong: Color(0xFFC5CCD4),
//     textPrimary: Color(0xFF111318),
//     textSecondary: Color(0xFF4E5663),
//     textMuted: Color(0xFF87909E),
//     danger: Color(0xFFD93036),
//   );
// }

// /// Compact typographic scale with tabular figures for studio metrics.
// final class StudioTypography {
//   const StudioTypography({
//     required this.title,
//     required this.section,
//     required this.body,
//     required this.bodyMedium,
//     required this.caption,
//     required this.mono,
//   });

//   final TextStyle title;
//   final TextStyle section;
//   final TextStyle body;
//   final TextStyle bodyMedium;
//   final TextStyle caption;
//   final TextStyle mono;

//   factory StudioTypography.from(StudioPalette p) => StudioTypography(
//     title: TextStyle(
//       fontSize: 15,
//       fontWeight: FontWeight.w600,
//       letterSpacing: -0.2,
//       color: p.textPrimary,
//       height: 1.3,
//     ),
//     section: TextStyle(
//       fontSize: 11,
//       fontWeight: FontWeight.w600,
//       letterSpacing: 0.6,
//       color: p.textSecondary,
//       height: 1.2,
//     ),
//     body: TextStyle(
//       fontSize: 13,
//       fontWeight: FontWeight.w400,
//       letterSpacing: -0.05,
//       color: p.textPrimary,
//       height: 1.35,
//     ),
//     bodyMedium: TextStyle(
//       fontSize: 13,
//       fontWeight: FontWeight.w500,
//       letterSpacing: -0.05,
//       color: p.textPrimary,
//       height: 1.35,
//     ),
//     caption: TextStyle(
//       fontSize: 11.5,
//       fontWeight: FontWeight.w400,
//       color: p.textSecondary,
//       height: 1.3,
//       fontFeatures: const [FontFeature.tabularFigures()],
//     ),
//     mono: TextStyle(
//       fontFamily: 'JetBrains Mono',
//       fontSize: 12,
//       fontWeight: FontWeight.w400,
//       color: p.textPrimary,
//       height: 1.35,
//       fontFeatures: const [FontFeature.tabularFigures()],
//     ),
//   );
// }

// /// Inherited theme provider—zero Material dependency.
// class StudioTheme extends InheritedWidget {
//   const StudioTheme({
//     super.key,
//     required this.palette,
//     required this.typography,
//     required super.child,
//   });

//   final StudioPalette palette;
//   final StudioTypography typography;

//   static StudioTheme of(BuildContext context) {
//     final result = context.dependOnInheritedWidgetOfExactType<StudioTheme>();
//     assert(result != null, 'No StudioTheme found in context');
//     return result!;
//   }

//   @override
//   bool updateShouldNotify(StudioTheme oldWidget) =>
//       palette != oldWidget.palette;
// }


// class HorizonStudioApp extends StatelessWidget {
//   const HorizonStudioApp({super.key, this.isDark = true});
//   final bool isDark;

//   @override
//   Widget build(BuildContext context) {
//     final palette = isDark ? StudioPalette.dark : StudioPalette.light;
//     final typography = StudioTypography.from(palette);

//     return StudioTheme(
//       palette: palette,
//       typography: typography,
//       child: WidgetsApp(
//         color: palette.accent,
//         builder: (context, child) => ColoredBox(
//           color: palette.canvas,
//           child: child ?? const SizedBox.shrink(),
//         ),
//         home: const StudioHomeScreen(),
//       ),
//     );
//   }
// }


// class StudioPanel extends StatelessWidget {
//   const StudioPanel({super.key, required this.title, required this.value});
//   final String title;
//   final String value;

//   @override
//   Widget build(BuildContext context) {
//     final theme = StudioTheme.of(context);
//     final colors = theme.palette;
//     final text = theme.typography;

//     return Container(
//       padding: const EdgeInsets.all(Gap.m),
//       decoration: BoxDecoration(
//         color: colors.surface,
//         borderRadius: RadiusToken.m,
//         border: Border.all(color: colors.border, width: 1),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(title.toUpperCase(), style: text.section),
//           const SizedBox(height: Gap.xs),
//           Text(value, style: text.mono),
//         ],
//       ),
//     );
//   }
// }

// extension StudioThemeX on BuildContext {
//   StudioTheme get studio => StudioTheme.of(this);
//   StudioPalette get colors => StudioTheme.of(this).palette;
//   StudioTypography get text => StudioTheme.of(this).typography;
// }

// // Usage: context.colors.surface | context.text.bodyMedium
