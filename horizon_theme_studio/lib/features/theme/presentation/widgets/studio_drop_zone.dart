import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/drop_router.dart';
import '../../../../core/files/file_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../icons/presentation/providers/icon_import_flows.dart';
import '../../data/dtos/theme_manifest_dto.dart';
import '../../domain/entities/theme_project.dart';
import '../providers/studio_document_notifier.dart';
import '../providers/studio_section_provider.dart';
import '../screens/studio_actions.dart';
import 'wallpaper_flows.dart';

/// Desktop drag and drop for the whole window. Files are routed by type:
/// a theme opens, an APK imports as an icon pack, fonts become the clock or
/// label font, and images (or folders of them) become icons or, on the
/// Wallpapers page, wallpapers.
class StudioDropZone extends ConsumerStatefulWidget {
  const StudioDropZone({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StudioDropZone> createState() => _StudioDropZoneState();
}

class _StudioDropZoneState extends ConsumerState<StudioDropZone> {
  bool _hovering = false;

  static const _allExtensions = [
    ThemeManifestDto.extension, 'zip', 'apk', 'ttf', 'otf', ...iconImageExtensions, //
  ];

  /// Highlights the icon tile under the pointer while dragging.
  void _track(Offset globalPosition) {
    final router = ref.read(dropRouterProvider);
    final onIcons = ref.read(studioSectionProvider) == StudioSection.icons;
    ref.read(dropHoverProvider.notifier).hover(
          router.overrideHandler == null && onIcons ? router.keyAt(globalPosition) : null,
        );
  }

  void _endDrag() {
    setState(() => _hovering = false);
    ref.read(dropHoverProvider.notifier).hover(null);
  }

  Future<void> _handle(DropDoneDetails details) async {
    final router = ref.read(dropRouterProvider);
    final tileKey = ref.read(studioSectionProvider) == StudioSection.icons
        ? router.keyAt(details.globalPosition)
        : null;
    _endDrag();
    final files = <PickedFile>[];
    final service = ref.read(fileServiceProvider);
    for (final item in details.files) {
      if (FileSystemEntity.isDirectorySync(item.path)) {
        files.addAll(await service.readFolder(item.path, extensions: iconImageExtensions));
      } else if (_allExtensions.contains(_ext(item.name))) {
        files.add(PickedFile(name: item.name, bytes: await item.readAsBytes(), path: item.path));
      }
    }
    if (files.isEmpty || !mounted) return;

    // An open dialog that accepts files (e.g. "Add a package icon") gets them.
    final override = router.overrideHandler;
    if (override != null) {
      await override(files);
      return;
    }

    final themes = files.where((f) => {ThemeManifestDto.extension, 'zip'}.contains(_ext(f.name))).toList();
    if (themes.isNotEmpty) {
      await StudioActions(context, ref).openDropped(themes.first);
      return;
    }
    final apk = files.where((f) => _ext(f.name) == 'apk').firstOrNull;
    if (apk != null) {
      ref.read(studioSectionProvider.notifier).show(StudioSection.icons);
      await IconImportFlows(context, ref).importIconPack(apk);
      return;
    }
    final font = files.where((f) => {'ttf', 'otf'}.contains(_ext(f.name))).firstOrNull;
    if (font != null) {
      await _assignFont(font);
      return;
    }

    final images = files.where((f) => iconImageExtensions.contains(_ext(f.name))).toList();
    if (images.isEmpty) return;
    if (ref.read(studioSectionProvider) == StudioSection.wallpapers) {
      final messenger = ScaffoldMessenger.of(context);
      final added = await addWallpaperFiles(ref.read(studioDocumentProvider.notifier), images);
      messenger.showSnackBar(SnackBar(content: Text('Added $added wallpaper${added == 1 ? '' : 's'}')));
      return;
    }
    // One image dropped onto a tile: that app's icon, no matching needed.
    if (tileKey != null && images.length == 1) {
      await IconImportFlows(context, ref).assignFile(tileKey, images.single);
      return;
    }
    ref.read(studioSectionProvider.notifier).show(StudioSection.icons);
    await IconImportFlows(context, ref).importImages(images);
  }

  Future<void> _assignFont(PickedFile font) async {
    final asset = ThemeAsset.fromFile(font.name, font.bytes);
    if (asset == null) return;
    final target = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Use ${font.name} for…'),
        children: [
          SimpleDialogOption(onPressed: () => Navigator.pop(context, 'clock'), child: const Text('The clock')),
          SimpleDialogOption(onPressed: () => Navigator.pop(context, 'labels'), child: const Text('App labels')),
        ],
      ),
    );
    if (target == null || !mounted) return;
    final doc = ref.read(studioDocumentProvider.notifier);
    if (target == 'clock') {
      doc.setClockFont(asset);
    } else {
      doc.setLabelFont(asset);
    }
    ref.read(studioSectionProvider.notifier).show(StudioSection.clock);
  }

  static String _ext(String name) {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hoveredTile = ref.watch(dropHoverProvider);
    return DropTarget(
      onDragEntered: (d) {
        setState(() => _hovering = true);
        _track(d.globalPosition);
      },
      onDragUpdated: (d) => _track(d.globalPosition),
      onDragExited: (_) => _endDrag(),
      onDragDone: _handle,
      child: Stack(
        children: [
          widget.child,
          if (_hovering && ref.read(dropRouterProvider).overrideHandler == null)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.primary, width: 2),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  alignment: Alignment.bottomCenter,
                  padding: const EdgeInsets.only(bottom: Gap.xxxl),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.inverseSurface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Gap.xl, vertical: Gap.lg),
                      child: Text(
                        hoveredTile != null
                            ? 'Drop to set this app\'s icon'
                            : 'Drop icons (PNG, WebP, JPEG, SVG), a folder, an icon pack APK, fonts or a .hztheme',
                        style: TextStyle(color: scheme.onInverseSurface, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
