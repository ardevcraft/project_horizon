import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/file_service.dart';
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

  Future<void> _handle(DropDoneDetails details) async {
    setState(() => _hovering = false);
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
    return DropTarget(
      onDragEntered: (_) => setState(() => _hovering = true),
      onDragExited: (_) => setState(() => _hovering = false),
      onDragDone: _handle,
      child: Stack(
        children: [
          widget.child,
          if (_hovering)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.08),
                    border: Border.all(color: scheme.primary, width: 2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Drop icons, a folder, an icon pack APK, fonts or a .hztheme',
                        style: Theme.of(context).textTheme.titleMedium,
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
