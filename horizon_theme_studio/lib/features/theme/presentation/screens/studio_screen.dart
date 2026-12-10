import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/platform_info.dart';
import '../../../icons/presentation/screens/icons_screen.dart';
import '../../domain/entities/validation_issue.dart';
import '../providers/studio_document_notifier.dart';
import '../providers/studio_section_provider.dart';
import '../providers/theme_providers.dart';
import '../widgets/preview_panel.dart';
import '../widgets/studio_drop_zone.dart';
import 'clock_screen.dart';
import 'details_screen.dart';
import 'export_screen.dart';
import 'studio_actions.dart';
import 'style_screen.dart';
import 'wallpapers_screen.dart';

/// The editor window: navigation, toolbar, current section and live preview.
class StudioScreen extends ConsumerWidget {
  const StudioScreen({super.key});

  static const _compactSections = [
    StudioSection.details,
    StudioSection.icons,
    StudioSection.style,
    StudioSection.clock,
    StudioSection.wallpapers,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(studioSectionProvider);
    final (name, dirty, canUndo, canRedo) = ref.watch(studioDocumentProvider.select(
      (d) => (d.project.name, d.dirty, d.canUndo, d.canRedo),
    ));
    final errorCount = ref.watch(validationProvider.select((v) => v.where((i) => i.isError).length));
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 840;
    final showPreview = width >= 1180 && section != StudioSection.export;
    final actions = StudioActions(context, ref);
    final doc = ref.read(studioDocumentProvider.notifier);
    final sections = ref.read(studioSectionProvider.notifier);
    final shown = !wide && section == StudioSection.export ? StudioSection.details : section;

    final mac = Platform.isMacOS;
    SingleActivator key(LogicalKeyboardKey k, {bool shift = false}) =>
        SingleActivator(k, meta: mac, control: !mac, shift: shift);

    final body = switch (shown) {
      StudioSection.details => const DetailsScreen(),
      StudioSection.icons => const IconsScreen(),
      StudioSection.style => const StyleScreen(),
      StudioSection.clock => const ClockScreen(),
      StudioSection.wallpapers => const WallpapersScreen(),
      StudioSection.export => const ExportScreen(),
    };

    void openChecks() {
      if (wide) {
        sections.show(StudioSection.export);
        return;
      }
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Check & export')),
          body: const ExportScreen(),
        ),
      ));
    }

    final scaffold = Scaffold(
      appBar: AppBar(
        titleSpacing: wide ? 20 : null,
        title: Row(
          children: [
            Flexible(child: Text(name.trim().isEmpty ? 'Untitled theme' : name, overflow: TextOverflow.ellipsis)),
            if (dirty)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Tooltip(
                  message: 'Unsaved changes',
                  child: Icon(Icons.circle, size: 8, color: Theme.of(context).colorScheme.primary),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(tooltip: 'Undo', onPressed: canUndo ? doc.undo : null, icon: const Icon(Icons.undo)),
          IconButton(tooltip: 'Redo', onPressed: canRedo ? doc.redo : null, icon: const Icon(Icons.redo)),
          if (!showPreview)
            IconButton(
              tooltip: 'Preview',
              icon: const Icon(Icons.smartphone),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const Dialog(
                  child: SizedBox(width: 380, height: 720, child: PreviewPanel()),
                ),
              ),
            ),
          IconButton(
            tooltip: errorCount == 0 ? 'Check & export' : '$errorCount problem(s)',
            onPressed: openChecks,
            icon: Badge(
              isLabelVisible: errorCount > 0,
              label: Text('$errorCount'),
              child: const Icon(Icons.task_alt),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'File',
            icon: const Icon(Icons.folder_open_outlined),
            onSelected: (v) => switch (v) {
              'new' => actions.newProject(),
              'open' => actions.open(),
              _ => actions.save(onFix: (s) => sections.show(StudioSection.forIssue(s))),
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'new', child: ListTile(leading: Icon(Icons.note_add_outlined), title: Text('New theme'))),
              PopupMenuItem(value: 'open', child: ListTile(leading: Icon(Icons.file_open_outlined), title: Text('Open…'))),
              PopupMenuItem(value: 'save', child: ListTile(leading: Icon(Icons.save_outlined), title: Text('Save .hztheme…'))),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, end: 12),
            child: FilledButton.icon(
              onPressed: () => actions.save(onFix: (s) => sections.show(StudioSection.forIssue(s))),
              icon: const Icon(Icons.ios_share, size: 18),
              label: const Text('Export'),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide) ...[
            NavigationRail(
              extended: width >= 1320,
              labelType: width >= 1320 ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              selectedIndex: StudioSection.values.indexOf(section),
              onDestinationSelected: (i) => sections.show(StudioSection.values[i]),
              destinations: [
                for (final s in StudioSection.values)
                  NavigationRailDestination(
                    icon: s == StudioSection.export && errorCount > 0
                        ? Badge(label: Text('$errorCount'), child: Icon(s.icon))
                        : Icon(s.icon),
                    selectedIcon: Icon(s.selectedIcon),
                    label: Text(s.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(child: body),
          if (showPreview) ...[
            const VerticalDivider(width: 1),
            const SizedBox(width: 380, child: PreviewPanel()),
          ],
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _compactSections.indexOf(shown),
              onDestinationSelected: (i) => sections.show(_compactSections[i]),
              destinations: [
                for (final s in _compactSections)
                  NavigationDestination(icon: Icon(s.icon), selectedIcon: Icon(s.selectedIcon), label: s.label),
              ],
            ),
    );

    return CallbackShortcuts(
      bindings: {
        key(LogicalKeyboardKey.keyS): () => actions.save(onFix: (s) => sections.show(StudioSection.forIssue(s))),
        key(LogicalKeyboardKey.keyO): actions.open,
        key(LogicalKeyboardKey.keyN): actions.newProject,
        key(LogicalKeyboardKey.keyZ): doc.undo,
        key(LogicalKeyboardKey.keyZ, shift: true): doc.redo,
        key(LogicalKeyboardKey.keyY): doc.redo,
      },
      child: Focus(
        autofocus: true,
        child: isDesktop ? StudioDropZone(child: scaffold) : scaffold,
      ),
    );
  }
}

/// Jumps to the editor section an issue belongs to.
void showIssueSection(WidgetRef ref, IssueSection section) =>
    ref.read(studioSectionProvider.notifier).show(StudioSection.forIssue(section));
