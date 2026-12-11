import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/platform_info.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/drop_slot.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../catalog/domain/entities/app_entry.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../theme/presentation/providers/studio_document_notifier.dart';
import '../providers/icon_import_flows.dart';
import '../providers/icons_view_notifier.dart';
import '../widgets/icon_detail_sheet.dart';
import '../widgets/icon_tile.dart';

class IconsScreen extends ConsumerWidget {
  const IconsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apps = ref.watch(visibleAppsProvider);
    final view = ref.watch(iconsViewProvider);
    final icons = ref.watch(studioDocumentProvider.select((d) => d.project.icons));
    final shape = ref.watch(studioDocumentProvider.select((d) => d.project.style.iconShape));
    final all = ref.watch(allAppsProvider);
    final installed = ref.watch(installedAppsProvider);
    final canListInstalled = ref.watch(catalogRepositoryProvider).canListInstalled;
    final viewer = ref.read(iconsViewProvider.notifier);
    final flows = IconImportFlows(context, ref);
    final selecting = view.selected.isNotEmpty;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final covered = all.where((a) => icons.containsKey(a.key)).length;
    final missing = apps.where((a) => !icons.containsKey(a.key)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Icons',
          subtitle: '${icons.length} icon${icons.length == 1 ? '' : 's'} in this theme'
              ' · $covered of ${all.length} known apps covered'
              '${installed.isLoading ? ' · reading installed apps…' : ''}',
          trailing: [
            OutlinedButton.icon(
              onPressed: flows.addPackageIcon,
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('Add a package icon'),
            ),
            _AddIconsMenu(flows: flows, missing: missing),
          ],
          bottom: all.isEmpty
              ? null
              : ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  child: LinearProgressIndicator(
                    value: covered / all.length,
                    minHeight: 4,
                    backgroundColor: scheme.surfaceContainer,
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xxxl, 0, Gap.xxxl, Gap.lg),
          child: Wrap(
            spacing: Gap.md,
            runSpacing: Gap.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 300,
                height: AppSize.inputHeight,
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search, size: AppSize.iconSize),
                    hintText: 'Search apps or packages',
                  ),
                  onChanged: viewer.search,
                ),
              ),
              SegmentedButton<IconFilter>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: [
                  for (final f in IconFilter.values)
                    if (f != IconFilter.installed || canListInstalled) ButtonSegment(value: f, label: Text(f.label)),
                ],
                selected: {view.filter},
                onSelectionChanged: (s) => viewer.filterBy(s.first),
              ),
            ],
          ),
        ),
        if (selecting) _SelectionBar(apps: apps, flows: flows),
        Expanded(
          child: apps.isEmpty
              ? _EmptyState(query: view.query, onAdd: flows.addPackageIcon)
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(Gap.xxxl, Gap.xs, Gap.xxxl, Gap.xxxl),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 124,
                    mainAxisExtent: 140,
                    crossAxisSpacing: Gap.lg,
                    mainAxisSpacing: Gap.lg,
                  ),
                  itemCount: apps.length,
                  itemBuilder: (context, i) {
                    final app = apps[i];
                    return DropSlot(
                      key: ValueKey(app.key),
                      dropKey: app.key,
                      builder: (context, hovered) => IconTile(
                        app: app,
                        asset: icons[app.key],
                        shape: shape,
                        selected: view.selected.contains(app.key),
                        dropHover: hovered,
                        onTap: () => selecting ? viewer.toggle(app.key) : _openDetail(context, app, flows),
                        onLongPress: () => viewer.toggle(app.key),
                      ),
                    );
                  },
                ),
        ),
        if (isDesktop)
          Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: scheme.outlineVariant))),
            padding: const EdgeInsets.symmetric(horizontal: Gap.xxxl, vertical: Gap.md),
            child: Row(
              children: [
                Icon(Icons.file_download_outlined, size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text(
                    'Drop an image on a tile to set that app\'s icon. Drop several files, a folder or an icon pack APK anywhere to import.',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text('Right-click or long-press to select', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
      ],
    );
  }

  static void _openDetail(BuildContext context, AppEntry app, IconImportFlows flows) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => IconDetailSheet(app: app, flows: flows),
    );
  }
}

class _AddIconsMenu extends StatelessWidget {
  const _AddIconsMenu({required this.flows, required this.missing});

  final IconImportFlows flows;
  final List<AppEntry> missing;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      builder: (context, controller, _) => ElevatedButton.icon(
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
        icon: const Icon(Icons.add, size: AppSize.iconSize),
        label: const Text('Add icons'),
      ),
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.image_outlined),
          onPressed: flows.pickImages,
          child: const _MenuText('Images…', 'PNG, WebP, JPEG or SVG, matched by file name'),
        ),
        if (isDesktop)
          MenuItemButton(
            leadingIcon: const Icon(Icons.folder_outlined),
            onPressed: flows.pickFolder,
            child: const _MenuText('Folder…', 'Every image inside, including subfolders'),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.inventory_2_outlined),
          onPressed: flows.pickIconPack,
          child: const _MenuText('Icon pack APK…', 'Nova / ADW / Apex style packs'),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.add_box_outlined),
          onPressed: flows.addPackageIcon,
          child: const _MenuText('Add a package icon…', 'Any package name with your own image'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.auto_awesome_outlined),
          onPressed: missing.isEmpty ? null : () => flows.generate(missing, title: 'Generate ${missing.length} icons'),
          child: _MenuText('Generate missing…', '${missing.length} apps in this view have no icon'),
        ),
      ],
    );
  }
}

class _MenuText extends StatelessWidget {
  const _MenuText(this.title, this.subtitle);
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: text.bodyMedium),
          Text(subtitle, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _SelectionBar extends ConsumerWidget {
  const _SelectionBar({required this.apps, required this.flows});

  final List<AppEntry> apps;
  final IconImportFlows flows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(iconsViewProvider.select((v) => v.selected));
    final viewer = ref.read(iconsViewProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(Gap.xxxl, 0, Gap.xxxl, Gap.lg),
      padding: const EdgeInsets.symmetric(horizontal: Gap.md),
      height: AppSize.toolbarHeight,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          IconButton(tooltip: 'Clear selection', onPressed: viewer.clearSelection, icon: const Icon(Icons.close)),
          Text('${selected.length} selected', style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
          const Spacer(),
          TextButton(onPressed: () => viewer.selectAll(apps.map((a) => a.key)), child: const Text('Select all')),
          TextButton.icon(
            onPressed: () {
              final targets = apps.where((a) => selected.contains(a.key)).toList();
              viewer.clearSelection();
              flows.generate(targets, title: 'Generate ${targets.length} icons');
            },
            icon: const Icon(Icons.auto_awesome_outlined, size: AppSize.iconSize),
            label: const Text('Generate'),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: () {
              ref.read(studioDocumentProvider.notifier).removeIcons(selected);
              viewer.clearSelection();
            },
            icon: const Icon(Icons.delete_outline, size: AppSize.iconSize),
            label: const Text('Remove icons'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query, required this.onAdd});

  final String query;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 40, color: scheme.onSurfaceVariant),
          const SizedBox(height: Gap.lg),
          Text(query.isEmpty ? 'No apps in this filter' : 'No apps match "$query"', style: text.titleMedium),
          const SizedBox(height: Gap.xs),
          Text('Add an icon for any package by name.', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: Gap.lg),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_box_outlined, size: AppSize.iconSize),
            label: const Text('Add a package icon'),
          ),
        ],
      ),
    );
  }
}
