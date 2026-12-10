import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/platform_info.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../catalog/domain/entities/app_entry.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../catalog/presentation/widgets/app_picker_dialog.dart';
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
    final total = ref.watch(allAppsProvider).length;
    final installed = ref.watch(installedAppsProvider);
    final viewer = ref.read(iconsViewProvider.notifier);
    final flows = IconImportFlows(context, ref);
    final selecting = view.selected.isNotEmpty;
    final scheme = Theme.of(context).colorScheme;

    final themedCount = icons.length;
    final missing = apps.where((a) => !icons.containsKey(a.key)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.s),
          child: Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search apps or packages'),
                  onChanged: viewer.search,
                ),
              ),
              for (final f in IconFilter.values)
                if (f != IconFilter.installed || ref.read(catalogRepositoryProvider).canListInstalled)
                  ChoiceChip(
                    label: Text(f.label),
                    selected: view.filter == f,
                    onSelected: (_) => viewer.filterBy(f),
                  ),
              MenuAnchor(
                builder: (context, controller, _) => FilledButton.tonalIcon(
                  onPressed: () => controller.isOpen ? controller.close() : controller.open(),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Add icons'),
                ),
                menuChildren: [
                  MenuItemButton(
                    leadingIcon: const Icon(Icons.image_outlined),
                    onPressed: flows.pickImages,
                    child: const Text('Images…'),
                  ),
                  if (isDesktop)
                    MenuItemButton(
                      leadingIcon: const Icon(Icons.folder_outlined),
                      onPressed: flows.pickFolder,
                      child: const Text('Folder of images…'),
                    ),
                  MenuItemButton(
                    leadingIcon: const Icon(Icons.inventory_2_outlined),
                    onPressed: flows.pickIconPack,
                    child: const Text('From an icon pack APK…'),
                  ),
                  MenuItemButton(
                    leadingIcon: const Icon(Icons.auto_awesome_outlined),
                    onPressed: missing.isEmpty
                        ? null
                        : () => flows.generate(missing, title: 'Generate ${missing.length} missing icons'),
                    child: Text('Generate missing (${missing.length})'),
                  ),
                  const Divider(),
                  MenuItemButton(
                    leadingIcon: const Icon(Icons.add),
                    onPressed: () async {
                      final app = await showAppPicker(context, ref.read(allAppsProvider), title: 'Add an app');
                      if (app == null || !context.mounted) return;
                      await flows.replaceIcon(app);
                    },
                    child: const Text('Icon for another app…'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.l),
          child: Row(
            children: [
              Text(
                '$themedCount icon${themedCount == 1 ? '' : 's'} · $total apps known'
                '${installed.isLoading ? ' · reading installed apps…' : ''}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const Spacer(),
              if (isDesktop)
                Text('Tip: drop images, a folder or an APK anywhere',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (selecting)
          Material(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.s),
              child: Row(
                children: [
                  IconButton(tooltip: 'Clear selection', onPressed: viewer.clearSelection, icon: const Icon(Icons.close)),
                  Text('${view.selected.length} selected'),
                  const Spacer(),
                  TextButton(
                    onPressed: () => viewer.selectAll(apps.map((a) => a.key)),
                    child: const Text('Select all'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      final targets = apps.where((a) => view.selected.contains(a.key)).toList();
                      viewer.clearSelection();
                      flows.generate(targets, title: 'Generate ${targets.length} icons');
                    },
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('Generate'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      ref.read(studioDocumentProvider.notifier).removeIcons(view.selected);
                      viewer.clearSelection();
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove icons'),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: Gap.s),
        Expanded(
          child: apps.isEmpty
              ? Center(
                  child: Text(view.query.isEmpty ? 'No apps in this filter.' : 'No apps match "${view.query}".'),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.xl),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 128,
                    mainAxisExtent: 148,
                    crossAxisSpacing: Gap.s,
                    mainAxisSpacing: Gap.s,
                  ),
                  itemCount: apps.length,
                  itemBuilder: (context, i) {
                    final app = apps[i];
                    return IconTile(
                      key: ValueKey(app.key),
                      app: app,
                      asset: icons[app.key],
                      shape: shape,
                      selected: view.selected.contains(app.key),
                      onTap: () => selecting ? viewer.toggle(app.key) : _openDetail(context, app, flows),
                      onLongPress: () => viewer.toggle(app.key),
                    );
                  },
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
