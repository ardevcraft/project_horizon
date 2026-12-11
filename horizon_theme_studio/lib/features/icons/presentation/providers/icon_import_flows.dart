import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/file_service.dart';
import '../../../../core/images/image_tools.dart';
import '../../../../core/platform/background.dart';
import '../../../catalog/domain/entities/app_entry.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../theme/domain/entities/theme_project.dart';
import '../../../theme/domain/usecases/validate_theme.dart';
import '../../../theme/presentation/providers/studio_document_notifier.dart';
import '../../data/repositories/icon_pack_repository_impl.dart';
import '../../domain/entities/icon_pack.dart';
import '../../domain/repositories/icon_pack_repository.dart';
import '../../domain/usecases/match_icon_files.dart';
import '../widgets/add_package_icon_dialog.dart';
import '../widgets/icon_generator_dialog.dart';
import '../widgets/icon_pack_dialog.dart';
import '../widgets/icon_renderer.dart';
import '../widgets/match_review_dialog.dart';

final iconPackRepositoryProvider = Provider<IconPackRepository>((ref) => const IconPackRepositoryImpl());

/// Icon artwork the studio accepts. SVG is rendered to PNG on import.
const iconImageExtensions = ['png', 'webp', 'jpg', 'jpeg', 'svg'];

/// The multi-step icon imports (match → review → process → apply), shared by
/// the Icons screen and window-level drag and drop.
class IconImportFlows {
  const IconImportFlows(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  StudioDocumentNotifier get _doc => ref.read(studioDocumentProvider.notifier);

  Future<void> pickImages() async {
    final files = await ref.read(fileServiceProvider).pick(
      extensions: iconImageExtensions,
      multiple: true,
      title: 'Choose icon images',
    );
    if (files.isEmpty || !context.mounted) return;
    await importImages(files);
  }

  Future<void> pickFolder() async {
    final files = await ref.read(fileServiceProvider).pickFolder(
      extensions: iconImageExtensions,
      title: 'Choose a folder of icons',
    );
    if (files.isEmpty || !context.mounted) return;
    await importImages(files);
  }

  /// Matches files to apps by name, lets the user review, then imports.
  Future<void> importImages(List<PickedFile> files) async {
    final apps = ref.read(allAppsProvider);
    final existing = ref.read(studioDocumentProvider).project.icons.keys.toSet();
    final matches = const MatchIconFiles()(files.map((f) => f.name), apps);
    final review = await showMatchReview(
      context,
      files: files,
      matches: matches,
      apps: apps,
      existingKeys: existing,
    );
    if (review == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final doc = _doc;

    final updates = <String, ThemeAsset>{};
    var unreadable = 0;
    for (var i = 0; i < files.length; i++) {
      final key = review.matches[i].key;
      if (key == null) continue;
      if (!review.replaceExisting && existing.contains(key)) continue;
      final asset = await prepareIconAsset(files[i].name, files[i].bytes);
      if (asset == null) {
        unreadable++;
        continue;
      }
      updates[key] = asset;
    }
    doc.setIcons(updates);
    messenger.showSnackBar(SnackBar(
      content: Text('Imported ${updates.length} icon${updates.length == 1 ? '' : 's'}'
          '${unreadable > 0 ? ' · $unreadable couldn\'t be read' : ''}'),
    ));
  }

  /// Sets [file] as the icon for [key] (a file dropped onto a tile).
  Future<void> assignFile(String key, PickedFile file) async {
    final messenger = ScaffoldMessenger.of(context);
    final doc = _doc;
    final label = ref.read(allAppsProvider).where((a) => a.key == key).firstOrNull?.label ?? key;
    final asset = await prepareIconAsset(file.name, file.bytes);
    if (asset == null) {
      messenger.showSnackBar(SnackBar(content: Text('${file.name} couldn\'t be read as an image.')));
      return;
    }
    doc.setIcons({key: asset});
    messenger.showSnackBar(SnackBar(content: Text('Icon set for $label')));
  }

  /// Opens "Add a package icon": any package name plus an image.
  Future<void> addPackageIcon() async {
    final result = await showAddPackageIconDialog(context);
    if (result == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    _doc.setIcons({result.$1: result.$2});
    messenger.showSnackBar(SnackBar(content: Text('Added an icon for ${result.$1}')));
  }

  /// Assigns one picked image to one app.
  Future<void> replaceIcon(AppEntry app) async {
    final files = await ref.read(fileServiceProvider).pick(extensions: iconImageExtensions, title: 'Icon for ${app.label}');
    if (files.isEmpty || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final doc = _doc;
    final asset = await prepareIconAsset(files.first.name, files.first.bytes);
    if (asset == null) {
      messenger.showSnackBar(const SnackBar(content: Text('That image couldn\'t be read.')));
      return;
    }
    doc.setIcons({app.key: asset});
  }

  Future<void> pickIconPack() async {
    final files = await ref.read(fileServiceProvider).pick(extensions: const ['apk'], title: 'Choose an icon pack APK');
    if (files.isEmpty || !context.mounted) return;
    await importIconPack(files.first);
  }

  Future<void> importIconPack(PickedFile file) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repo = ref.read(iconPackRepositoryProvider);
    final apps = ref.read(allAppsProvider);
    final doc = _doc;
    final existing = ref.read(studioDocumentProvider).project.icons.keys.toSet();

    unawaited(showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(children: [
          CircularProgressIndicator(),
          SizedBox(width: 20),
          Expanded(child: Text('Reading icon pack…')),
        ]),
      ),
    ));
    try {
      final pack = await runInBackground(_readIconPack, (repo, file.bytes)).whenComplete(() => navigator.pop());
      if (!context.mounted) return;

      final known = {for (final a in apps) a.packageName};
      final options = await showIconPackDialog(context, fileName: file.name, pack: pack, knownApps: known.length);
      if (options == null) return;

      final updates = <String, ThemeAsset>{};
      for (final e in pack.entries) {
        if (updates.length + existing.length >= PackLimits.maxIcons) break;
        final image = e.image;
        final ext = e.extension;
        if (image == null || ext == null || !ThemeAsset.imageExtensions.contains(ext)) continue;
        if (options.onlyKnownApps && !known.contains(e.packageName)) continue;
        final key = options.byPackage ? e.packageName : e.componentKey;
        if (updates.containsKey(key)) continue;
        if (!options.replaceExisting && existing.contains(key)) continue;
        updates[key] = ThemeAsset(bytes: image, extension: ext);
      }
      doc.setIcons(updates);
      messenger.showSnackBar(SnackBar(content: Text('Imported ${updates.length} icons from ${file.name}')));
    } on IconPackException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Couldn\'t read ${file.name}: $e')));
    }
  }

  /// Generates icons for [targets] with one style.
  Future<void> generate(List<AppEntry> targets, {required String title}) async {
    if (targets.isEmpty) return;
    final style = await showIconGenerator(
      context,
      title: title,
      actionLabel: targets.length == 1 ? 'Use icon' : 'Generate ${targets.length}',
      samples: [for (final a in targets.take(4)) (a.label, a.icon)],
    );
    if (style == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final doc = _doc;
    final updates = <String, ThemeAsset>{};
    for (final app in targets) {
      final png = await renderGeneratedIcon(style, label: app.label, appIcon: app.icon);
      updates[app.key] = ThemeAsset(bytes: png, extension: 'png');
    }
    doc.setIcons(updates);
    messenger.showSnackBar(SnackBar(content: Text('Generated ${updates.length} icon${updates.length == 1 ? '' : 's'}')));
  }
}

IconPackContents _readIconPack((IconPackRepository, Uint8List) a) => a.$1.readApk(a.$2);

/// Keeps reasonable artwork as-is and scales down huge images.
Future<ThemeAsset?> prepareIconAsset(String fileName, Uint8List bytes) async {
  final dot = fileName.lastIndexOf('.');
  final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  if (ext != 'svg' && !ThemeAsset.imageExtensions.contains(ext)) return null;
  final prepared = await ImageTools.prepareIcon(bytes, ext);
  if (prepared == null) return null;
  return ThemeAsset(bytes: prepared.$1, extension: prepared.$2);
}
