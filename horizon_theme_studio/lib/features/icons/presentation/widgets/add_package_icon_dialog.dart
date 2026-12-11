import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/drop_router.dart';
import '../../../../core/files/file_service.dart';
import '../../../../core/platform/platform_info.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/file_thumb.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../theme/domain/entities/theme_project.dart';
import '../../../theme/domain/usecases/validate_theme.dart';
import '../../../theme/presentation/providers/studio_document_notifier.dart';
import '../providers/icon_import_flows.dart';

/// Any package name plus an image (PNG, WebP, JPEG or SVG). Returns
/// `(key, asset)`, or `null` on cancel.
Future<(String, ThemeAsset)?> showAddPackageIconDialog(BuildContext context) {
  return showDialog<(String, ThemeAsset)>(context: context, builder: (_) => const _AddPackageIconDialog());
}

/// Accepts a Play Store link and keeps just the package: links are the
/// easiest place to find an app's package name.
String normalizePackageInput(String input) {
  final text = input.trim();
  final id = RegExp(r'[?&]id=([A-Za-z0-9_.]+)').firstMatch(text);
  return id != null ? id.group(1)! : text;
}

class _AddPackageIconDialog extends ConsumerStatefulWidget {
  const _AddPackageIconDialog();

  @override
  ConsumerState<_AddPackageIconDialog> createState() => _AddPackageIconDialogState();
}

class _AddPackageIconDialogState extends ConsumerState<_AddPackageIconDialog> {
  final _package = TextEditingController();
  late final DropRouter _router = ref.read(dropRouterProvider);
  PickedFile? _file;
  ThemeAsset? _asset;
  bool _busy = false;
  String? _imageError;

  @override
  void initState() {
    super.initState();
    _router.overrideHandler = _onDrop;
  }

  @override
  void dispose() {
    if (_router.overrideHandler == _onDrop) _router.overrideHandler = null;
    _package.dispose();
    super.dispose();
  }

  Future<void> _onDrop(List<PickedFile> files) async {
    final image = files.where((f) => iconImageExtensions.any((e) => f.name.toLowerCase().endsWith('.$e'))).firstOrNull;
    if (image != null) await _use(image);
  }

  Future<void> _pick() async {
    final files = await ref.read(fileServiceProvider).pick(extensions: iconImageExtensions, title: 'Icon image');
    if (files.isNotEmpty) await _use(files.first);
  }

  Future<void> _use(PickedFile file) async {
    setState(() {
      _busy = true;
      _imageError = null;
    });
    final asset = await prepareIconAsset(file.name, file.bytes);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _file = asset == null ? null : file;
      _asset = asset;
      _imageError = asset == null ? '${file.name} couldn\'t be read as an image.' : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final key = normalizePackageInput(_package.text);
    final valid = isValidIconKey(key);
    final apps = ref.watch(allAppsProvider);
    final known = apps.where((a) => a.key == key || a.packageName == key).firstOrNull;
    final replaces = ref.watch(studioDocumentProvider.select((d) => d.project.icons.containsKey(key)));
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final String? helper;
    if (key.isEmpty) {
      helper = 'Paste a package name or a Play Store link.';
    } else if (!valid) {
      helper = null;
    } else if (replaces) {
      helper = 'This replaces the theme\'s current icon for ${known?.label ?? key}.';
    } else if (known != null) {
      helper = 'Matches ${known.label}.';
    } else {
      helper = 'Not in the catalog, which is fine if you know the app\'s package.';
    }

    final well = Semantics(
      button: true,
      label: _file == null ? 'Choose icon image' : 'Replace icon image',
      child: InkWell(
        onTap: _busy ? null : _pick,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          width: 148,
          height: 148,
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: _imageError != null ? scheme.error : scheme.outline),
          ),
          alignment: Alignment.center,
          child: _busy
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : _asset != null
                  ? Padding(
                      padding: const EdgeInsets.all(Gap.xl),
                      child: Image.memory(_asset!.bytes, gaplessPlayback: true),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, size: 28, color: scheme.primary),
                        const SizedBox(height: Gap.md),
                        Text(isDesktop ? 'Drop or click' : 'Tap to choose', style: text.labelMedium),
                        Text('PNG · WebP · JPEG · SVG', style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                      ],
                    ),
        ),
      ),
    );

    return AlertDialog(
      title: const Text('Add a package icon'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Give any app an icon by its package name, including apps that aren\'t in the list.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: Gap.xl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                well,
                const SizedBox(width: Gap.xl),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Package', style: text.labelLarge),
                      const SizedBox(height: Gap.sm),
                      TextField(
                        controller: _package,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'com.example.app',
                          helperText: helper,
                          helperMaxLines: 2,
                          errorText: key.isNotEmpty && !valid ? 'Use package or package/activity' : null,
                        ),
                      ),
                      const SizedBox(height: Gap.lg),
                      if (_file != null && _asset != null)
                        Row(children: [
                          FileThumb(name: _file!.name, bytes: _file!.bytes, size: 20),
                          const SizedBox(width: Gap.md),
                          Expanded(
                            child: Text(
                              '${_file!.name} → ${_asset!.extension.toUpperCase()} · ${formatBytes(_asset!.bytes.length)}',
                              style: text.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ]),
                      if (_imageError != null)
                        Text(_imageError!, style: text.bodySmall?.copyWith(color: scheme.error)),
                      if (_file?.name.toLowerCase().endsWith('.svg') ?? false)
                        Padding(
                          padding: const EdgeInsets.only(top: Gap.xs),
                          child: Text('SVG is rendered to a 256 px PNG, since the launcher reads bitmaps.',
                              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: valid && _asset != null ? () => Navigator.pop(context, (key, _asset!)) : null,
          child: Text(replaces ? 'Replace icon' : 'Add icon'),
        ),
      ],
    );
  }
}
