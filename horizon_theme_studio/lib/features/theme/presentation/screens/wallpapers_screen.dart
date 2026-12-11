import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/file_service.dart';
import '../../../../core/images/image_tools.dart';
import '../../../../core/platform/platform_info.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/synced_text_field.dart';
import '../../domain/entities/theme_project.dart';
import '../../domain/usecases/validate_theme.dart';
import '../providers/studio_document_notifier.dart';
import '../widgets/phone_preview.dart';
import '../widgets/wallpaper_flows.dart';

const _imageExtensions = ['png', 'webp', 'jpg', 'jpeg'];

class WallpapersScreen extends ConsumerWidget {
  const WallpapersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallpapers = ref.watch(studioDocumentProvider.select((d) => d.project.wallpapers));
    final doc = ref.read(studioDocumentProvider.notifier);

    Future<void> add() async {
      final messenger = ScaffoldMessenger.of(context);
      final files = await ref.read(fileServiceProvider).pick(
        extensions: _imageExtensions,
        multiple: true,
        title: 'Choose wallpapers',
      );
      if (files.isEmpty) return;
      final added = await addWallpaperFiles(doc, files);
      messenger.showSnackBar(SnackBar(content: Text('Added $added wallpaper${added == 1 ? '' : 's'}')));
    }

    return PageBody(
      maxWidth: 980,
      title: 'Wallpapers',
      subtitle: 'Wallpapers to ship with the theme, and the picture shown in the theme gallery.',
      children: [
      SectionCard(
        title: 'Wallpapers',
        subtitle: isDesktop
            ? 'The first one is applied when the theme is installed. Drop images here to add more.'
            : 'The first one is applied when the theme is installed.',
        trailing: OutlinedButton.icon(
          onPressed: wallpapers.length >= PackLimits.maxWallpapers ? null : add,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
        children: [
          if (wallpapers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(Gap.xl),
              child: Center(child: Text('No wallpapers yet.')),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.l),
              child: Wrap(
                spacing: Gap.m,
                runSpacing: Gap.m,
                children: [
                  for (final (i, w) in wallpapers.indexed)
                    _WallpaperCard(
                      key: ObjectKey(w.image),
                      item: w,
                      index: i,
                      count: wallpapers.length,
                      onRename: (name) => doc.updateWallpaper(i, w.copyWith(name: name)),
                      onMove: (to) => doc.moveWallpaper(i, to),
                      onRemove: () => doc.removeWallpaper(i),
                    ),
                ],
              ),
            ),
        ],
      ),
      const _GalleryPreviewCard(),
      ],
    );
  }
}

class _WallpaperCard extends StatelessWidget {
  const _WallpaperCard({
    super.key,
    required this.item,
    required this.index,
    required this.count,
    required this.onRename,
    required this.onMove,
    required this.onRemove,
  });

  final ThemeWallpaperItem item;
  final int index;
  final int count;
  final ValueChanged<String> onRename;
  final ValueChanged<int> onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = item.thumb ?? item.image;
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(shown.bytes, cacheWidth: 360, fit: BoxFit.cover, gaplessPlayback: true),
                  if (index == 0)
                    PositionedDirectional(
                      start: 8,
                      top: 8,
                      child: Chip(
                        visualDensity: VisualDensity.compact,
                        label: const Text('Default'),
                        backgroundColor: scheme.primaryContainer,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.s),
          SyncedTextField(label: 'Name', value: item.name, onChanged: onRename),
          Row(
            children: [
              IconButton(
                tooltip: 'Move earlier',
                onPressed: index > 0 ? () => onMove(index - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                tooltip: 'Move later',
                onPressed: index < count - 1 ? () => onMove(index + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
              const Spacer(),
              Text(formatBytes(item.image.bytes.length), style: Theme.of(context).textTheme.labelSmall),
              IconButton(tooltip: 'Remove', onPressed: onRemove, icon: const Icon(Icons.delete_outline)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The portrait image the launcher shows in its theme gallery: captured from
/// the live preview or picked from a file.
class _GalleryPreviewCard extends ConsumerStatefulWidget {
  const _GalleryPreviewCard();

  @override
  ConsumerState<_GalleryPreviewCard> createState() => _GalleryPreviewCardState();
}

class _GalleryPreviewCardState extends ConsumerState<_GalleryPreviewCard> {
  final _boundary = GlobalKey();
  bool _capturing = false;

  Future<void> _capture() async {
    final render = _boundary.currentContext?.findRenderObject();
    if (render is! RenderRepaintBoundary) return;
    setState(() => _capturing = true);
    final png = await ImageTools.capture(render, pixelRatio: 3);
    if (!mounted) return;
    setState(() => _capturing = false);
    if (png != null) ref.read(studioDocumentProvider.notifier).setPreview(ThemeAsset(bytes: png, extension: 'png'));
  }

  Future<void> _pick() async {
    final files = await ref.read(fileServiceProvider).pick(extensions: _imageExtensions, title: 'Gallery preview image');
    if (files.isEmpty || !mounted) return;
    final png = await ImageTools.fitPng(files.first.bytes, maxWidth: 720, maxHeight: 1560);
    if (png == null || !mounted) return;
    ref.read(studioDocumentProvider.notifier).setPreview(ThemeAsset(bytes: png, extension: 'png'));
  }

  @override
  Widget build(BuildContext context) {
    final preview = ref.watch(studioDocumentProvider.select((d) => d.project.preview));
    final text = Theme.of(context).textTheme;
    return SectionCard(
      title: 'Gallery preview',
      subtitle: 'Shown on the theme\'s card in the launcher. Capture the live preview or use your own screenshot.',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.l),
          child: Wrap(
            spacing: Gap.xl,
            runSpacing: Gap.l,
            children: [
              Column(children: [
                Text('Live preview', style: text.labelLarge),
                const SizedBox(height: Gap.s),
                SizedBox(
                  width: 220,
                  child: RepaintBoundary(key: _boundary, child: const PhonePreview()),
                ),
                const SizedBox(height: Gap.s),
                ElevatedButton.icon(
                  onPressed: _capturing ? null : _capture,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Use as preview'),
                ),
              ]),
              Column(children: [
                Text('Current preview', style: text.labelLarge),
                const SizedBox(height: Gap.s),
                SizedBox(
                  width: 220,
                  child: AspectRatio(
                    aspectRatio: 9 / 19.5,
                    child: preview == null
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Center(child: Text('None')),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.memory(preview.bytes, fit: BoxFit.cover, gaplessPlayback: true),
                          ),
                  ),
                ),
                const SizedBox(height: Gap.s),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  OutlinedButton(onPressed: _pick, child: const Text('Pick image…')),
                  if (preview != null)
                    IconButton(
                      tooltip: 'Remove preview',
                      onPressed: () => ref.read(studioDocumentProvider.notifier).setPreview(null),
                      icon: const Icon(Icons.delete_outline),
                    ),
                ]),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}
