import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/domain/entities/app_entry.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/entities/style_config.dart';
import '../../domain/entities/theme_project.dart';
import '../providers/font_providers.dart';
import '../providers/studio_document_notifier.dart';
import 'clock_preview.dart';
import 'icon_shape.dart';

enum PreviewScreen { home, drawer }

/// A phone mock that shows the theme as the launcher would draw it.
class PhonePreview extends ConsumerWidget {
  const PhonePreview({super.key, this.screen = PreviewScreen.home, this.wallpaperIndex = 0});

  final PreviewScreen screen;
  final int wallpaperIndex;

  // Launcher defaults, used where the theme leaves a setting alone.
  static const _defaultIconSize = 100;
  static const _defaultBlur = 28;
  static const _defaultDrawerOpacity = 92;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(studioDocumentProvider.select((d) => d.project));
    final fonts = ref.watch(themeFontFamiliesProvider).value ?? const ThemeFontFamilies();
    final apps = ref.watch(allAppsProvider);
    final wallpaper = project.wallpapers.isEmpty
        ? null
        : project.wallpapers[wallpaperIndex.clamp(0, project.wallpapers.length - 1)];

    return AspectRatio(
      aspectRatio: 9 / 19.5,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(w * 0.12),
            border: Border.all(color: Colors.black, width: w * 0.025),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(w * 0.1),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _Wallpaper(asset: wallpaper?.image),
                if (screen == PreviewScreen.home)
                  _HomeScreen(project: project, fonts: fonts, apps: _previewApps(project, apps), width: w)
                else
                  _DrawerScreen(project: project, fonts: fonts, apps: _previewApps(project, apps), width: w),
                _StatusBar(width: w),
              ],
            ),
          ),
        );
      }),
    );
  }

  /// Apps with theme icons first (so the preview shows the theme's work),
  /// then others to fill the grid.
  static List<AppEntry> _previewApps(ThemeProject project, List<AppEntry> apps) {
    final themed = apps.where((a) => project.icons.containsKey(a.key)).toList()
      ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    final rest = apps.where((a) => !project.icons.containsKey(a.key));
    return [...themed, ...rest].take(40).toList();
  }

  static int iconSize(StyleConfig s) => s.iconSizePercent ?? _defaultIconSize;
  static double blurSigma(StyleConfig s, double w) => (s.blurRadius ?? _defaultBlur) * w / 400 / 2;
}

class _Wallpaper extends StatelessWidget {
  const _Wallpaper({this.asset});
  final ThemeAsset? asset;

  @override
  Widget build(BuildContext context) {
    final a = asset;
    if (a == null) {
      return const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
      );
    }
    return Image.memory(a.bytes, fit: BoxFit.cover, gaplessPlayback: true, filterQuality: FilterQuality.medium);
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: Colors.white, fontSize: width * 0.04, fontWeight: FontWeight.w600);
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(width * 0.08, width * 0.035, width * 0.08, 0),
        child: Row(
          children: [
            Text('9:41', style: style),
            const Spacer(),
            Icon(Icons.signal_cellular_alt, size: width * 0.045, color: Colors.white),
            SizedBox(width: width * 0.01),
            Icon(Icons.wifi, size: width * 0.045, color: Colors.white),
            SizedBox(width: width * 0.01),
            Icon(Icons.battery_full, size: width * 0.045, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({required this.project, required this.fonts, required this.apps, required this.width});

  final ThemeProject project;
  final ThemeFontFamilies fonts;
  final List<AppEntry> apps;
  final double width;

  @override
  Widget build(BuildContext context) {
    final s = project.style;
    final w = width;
    final dock = apps.take(4).toList();
    final grid = apps.skip(4).take(16).toList();
    final showDock = s.showDockBackground ?? true;
    final blur = s.blurHome ?? true;

    return Padding(
      padding: EdgeInsets.fromLTRB(w * 0.05, w * 0.16, w * 0.05, w * 0.05),
      child: Column(
        children: [
          SizedBox(
            height: w * 0.5,
            child: ClockPreview(
              style: s.clock ?? const ClockStyle(),
              accent: Theme.of(context).colorScheme.primaryContainer,
              time: DateTime(2026, 12, 7, 9, 41, 27),
              themeFontFamily: fonts.clock,
            ),
          ),
          const Spacer(),
          _IconGrid(apps: grid, project: project, fonts: fonts, columns: 4, width: w * 0.9),
          SizedBox(height: w * 0.05),
          ClipRRect(
            borderRadius: BorderRadius.circular(w * 0.08),
            child: BackdropFilter(
              enabled: showDock && blur,
              filter: ui.ImageFilter.blur(
                sigmaX: PhonePreview.blurSigma(s, w),
                sigmaY: PhonePreview.blurSigma(s, w),
              ),
              child: Container(
                color: showDock ? Colors.white.withValues(alpha: 0.18) : Colors.transparent,
                padding: EdgeInsets.symmetric(vertical: w * 0.03),
                child: _IconGrid(
                  apps: dock,
                  project: project,
                  fonts: fonts,
                  columns: 4,
                  width: w * 0.9,
                  labels: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerScreen extends StatelessWidget {
  const _DrawerScreen({required this.project, required this.fonts, required this.apps, required this.width});

  final ThemeProject project;
  final ThemeFontFamilies fonts;
  final List<AppEntry> apps;
  final double width;

  @override
  Widget build(BuildContext context) {
    final s = project.style;
    final w = width;
    final dark = switch (s.themeMode ?? LauncherThemeMode.system) {
      LauncherThemeMode.dark => true,
      LauncherThemeMode.light => false,
      LauncherThemeMode.system => MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
    final opacity = (s.drawerOpacity ?? PhonePreview._defaultDrawerOpacity) / 100;
    final sorted = [...apps]..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));

    return BackdropFilter(
      enabled: s.blurDrawer ?? true,
      filter: ui.ImageFilter.blur(sigmaX: PhonePreview.blurSigma(s, w), sigmaY: PhonePreview.blurSigma(s, w)),
      child: ColoredBox(
        color: (dark ? const Color(0xFF111316) : const Color(0xFFF4F5F7)).withValues(alpha: opacity),
        child: Padding(
          padding: EdgeInsets.fromLTRB(w * 0.04, w * 0.16, w * 0.04, 0),
          child: Column(
            children: [
              Container(
                height: w * 0.11,
                decoration: BoxDecoration(
                  color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(w * 0.06),
                ),
                alignment: AlignmentDirectional.centerStart,
                padding: EdgeInsets.symmetric(horizontal: w * 0.04),
                child: Row(
                  children: [
                    Icon(Icons.search, size: w * 0.05, color: dark ? Colors.white70 : Colors.black54),
                    SizedBox(width: w * 0.02),
                    Text('Search apps',
                        style: TextStyle(fontSize: w * 0.04, color: dark ? Colors.white70 : Colors.black54)),
                  ],
                ),
              ),
              SizedBox(height: w * 0.05),
              _IconGrid(
                apps: sorted.take(30).toList(),
                project: project,
                fonts: fonts,
                columns: 5,
                width: w * 0.92,
                labelColor: dark ? Colors.white : Colors.black87,
                labelShadow: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconGrid extends StatelessWidget {
  const _IconGrid({
    required this.apps,
    required this.project,
    required this.fonts,
    required this.columns,
    required this.width,
    this.labels = true,
    this.labelColor = Colors.white,
    this.labelShadow = true,
  });

  final List<AppEntry> apps;
  final ThemeProject project;
  final ThemeFontFamilies fonts;
  final int columns;
  final double width;
  final bool labels;
  final Color labelColor;
  final bool labelShadow;

  @override
  Widget build(BuildContext context) {
    final s = project.style;
    final cell = width / columns;
    final icon = cell * 0.62 * PhonePreview.iconSize(s) / 100;
    final showLabels = labels && (s.showLabels ?? true);
    final labelStyle = TextStyle(
      color: labelColor,
      fontSize: cell * 0.15,
      fontFamily: fonts.labels,
      height: 1.1,
      shadows: labelShadow ? const [Shadow(color: Color(0x88000000), blurRadius: 3)] : null,
    );

    return Wrap(
      children: [
        for (final app in apps)
          SizedBox(
            width: cell,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: cell * 0.08),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: icon,
                    child: AppIconArt(app: app, asset: project.icons[app.key], shape: s.iconShape),
                  ),
                  if (showLabels) ...[
                    SizedBox(height: cell * 0.06),
                    Text(app.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// An app's artwork: the theme's icon, else its installed icon, else a
/// placeholder with its initial (so missing icons are easy to spot).
class AppIconArt extends StatelessWidget {
  const AppIconArt({super.key, required this.app, this.asset, this.shape, this.dimMissing = false});

  final AppEntry app;
  final ThemeAsset? asset;
  final IconShape? shape;
  final bool dimMissing;

  @override
  Widget build(BuildContext context) {
    final themed = asset;
    if (themed != null) {
      return IconShapeClip(
        shape: shape,
        child: Image.memory(themed.bytes, gaplessPlayback: true, filterQuality: FilterQuality.medium, fit: BoxFit.contain),
      );
    }
    final own = app.icon;
    final Widget art = own != null
        ? Image.memory(own, gaplessPlayback: true, fit: BoxFit.contain)
        : LayoutBuilder(builder: (context, c) {
            final scheme = Theme.of(context).colorScheme;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(c.maxWidth * 0.28),
              ),
              child: Center(
                child: Text(
                  app.label.isEmpty ? '?' : app.label.characters.first.toUpperCase(),
                  style: TextStyle(fontSize: c.maxWidth * 0.42, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant),
                ),
              ),
            );
          });
    return Opacity(opacity: dimMissing ? 0.45 : 1, child: art);
  }
}
