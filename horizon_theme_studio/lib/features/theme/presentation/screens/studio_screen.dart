import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/platform_info.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../icons/presentation/screens/icons_screen.dart';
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

/// The editor window. Desktop and tablets get a sidebar and toolbar; phones
/// get an app bar and bottom navigation.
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
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 840;
    final shown = !wide && section == StudioSection.export ? StudioSection.details : section;
    final actions = StudioActions(context, ref);
    final doc = ref.read(studioDocumentProvider.notifier);
    final sections = ref.read(studioSectionProvider.notifier);
    void save() => actions.save(onFix: (s) => sections.show(StudioSection.forIssue(s)));

    final body = switch (shown) {
      StudioSection.details => const DetailsScreen(),
      StudioSection.icons => const IconsScreen(),
      StudioSection.style => const StyleScreen(),
      StudioSection.clock => const ClockScreen(),
      StudioSection.wallpapers => const WallpapersScreen(),
      StudioSection.export => const ExportScreen(),
    };

    final Widget scaffold = wide
        ? _DesktopLayout(section: section, body: body, actions: actions, onSave: save, width: width)
        : _CompactLayout(section: shown, body: body, actions: actions, onSave: save);

    final mac = Platform.isMacOS;
    SingleActivator key(LogicalKeyboardKey k, {bool shift = false}) =>
        SingleActivator(k, meta: mac, control: !mac, shift: shift);

    return CallbackShortcuts(
      bindings: {
        key(LogicalKeyboardKey.keyS): save,
        key(LogicalKeyboardKey.keyO): actions.open,
        key(LogicalKeyboardKey.keyN): actions.newProject,
        key(LogicalKeyboardKey.keyZ): doc.undo,
        key(LogicalKeyboardKey.keyZ, shift: true): doc.redo,
        key(LogicalKeyboardKey.keyY): doc.redo,
      },
      child: Focus(autofocus: true, child: isDesktop ? StudioDropZone(child: scaffold) : scaffold),
    );
  }
}

// region desktop

class _DesktopLayout extends ConsumerWidget {
  const _DesktopLayout({
    required this.section,
    required this.body,
    required this.actions,
    required this.onSave,
    required this.width,
  });

  final StudioSection section;
  final Widget body;
  final StudioActions actions;
  final VoidCallback onSave;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final showPreview = width >= 1180 && section != StudioSection.export;
    return Scaffold(
      body: Row(
        children: [
          const _Sidebar(),
          VerticalDivider(width: 1, color: scheme.outline),
          Expanded(
            child: Column(
              children: [
                _Toolbar(actions: actions, onSave: onSave, inlinePreview: showPreview),
                Divider(height: 1, color: scheme.outline),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: ColoredBox(color: scheme.surfaceContainerLowest, child: body),
                      ),
                      if (showPreview) ...[
                        VerticalDivider(width: 1, color: scheme.outline),
                        SizedBox(
                          width: 360,
                          child: ColoredBox(color: scheme.surface, child: const PreviewPanel()),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(studioSectionProvider);
    final (name, fileName, dirty, icons, wallpapers) = ref.watch(
      studioDocumentProvider.select(
        (d) => (
          d.project.name,
          d.fileName,
          d.dirty,
          d.project.icons.length,
          d.project.wallpapers.length,
        ),
      ),
    );
    final (errors, warnings) = ref.watch(
      validationProvider.select(
        (v) => (v.where((i) => i.isError).length, v.where((i) => !i.isError).length),
      ),
    );
    final sections = ref.read(studioSectionProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    String? countFor(StudioSection s) => switch (s) {
      StudioSection.icons => icons == 0 ? null : '$icons',
      StudioSection.wallpapers => wallpapers == 0 ? null : '$wallpapers',
      _ => null,
    };

    return SizedBox(
      width: AppSize.sidebarWidth,
      child: ColoredBox(
        color: scheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.xl, Gap.xl, Gap.lg),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/app_icon.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: Gap.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme Studio',
                          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'for HorizonLauncher',
                          style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: Gap.lg),
              padding: const EdgeInsets.all(Gap.lg),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.trim().isEmpty ? 'Untitled theme' : name,
                          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          fileName ?? 'Not saved yet',
                          style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (dirty)
                    Tooltip(
                      message: 'Unsaved changes',
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Gap.lg),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
                children: [
                  for (final s in StudioSection.values) ...[
                    if (s == StudioSection.export) Divider(height: Gap.xxl, color: scheme.outline),
                    _NavItem(
                      section: s,
                      selected: s == section,
                      count: countFor(s),
                      status: s == StudioSection.export
                          ? (errors > 0
                                ? _NavStatus.error
                                : (warnings > 0 ? _NavStatus.warning : _NavStatus.ok))
                          : null,
                      statusText: s == StudioSection.export && errors > 0 ? '$errors' : null,
                      onTap: () => sections.show(s),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Gap.lg),
              child: Text(
                errors > 0
                    ? '$errors problem${errors == 1 ? '' : 's'} before export'
                    : warnings > 0
                    ? 'Ready · $warnings note${warnings == 1 ? '' : 's'}'
                    : 'Ready to export',
                style: text.labelSmall?.copyWith(
                  color: errors > 0 ? AppColors.error : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _NavStatus { ok, warning, error }

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.selected,
    required this.onTap,
    this.count,
    this.status,
    this.statusText,
  });

  final StudioSection section;
  final bool selected;
  final VoidCallback onTap;
  final String? count;
  final _NavStatus? status;
  final String? statusText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurface;

    final Widget? trailing = switch (status) {
      _NavStatus.error => _Pill(text: statusText ?? '!', color: AppColors.error),
      _NavStatus.warning => const Icon(Icons.info_outline, size: 16, color: AppColors.warning),
      _NavStatus.ok => const Icon(Icons.check_circle, size: 16, color: AppColors.success),
      null =>
        count == null
            ? null
            : Text(count!, style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: SizedBox(
            height: AppSize.buttonHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
              child: Row(
                children: [
                  Icon(
                    selected ? section.selectedIcon : section.icon,
                    size: AppSize.iconSize,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: Gap.lg),
                  Expanded(
                    child: Text(
                      section.label,
                      style: TextStyle(
                        fontSize: 13,
                        color: fg,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.actions, required this.onSave, required this.inlinePreview});

  final StudioActions actions;
  final VoidCallback onSave;
  final bool inlinePreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (canUndo, canRedo) = ref.watch(
      studioDocumentProvider.select((d) => (d.canUndo, d.canRedo)),
    );
    final doc = ref.read(studioDocumentProvider.notifier);
    final mac = Platform.isMacOS;
    final mod = mac ? '⌘' : 'Ctrl+';

    return Container(
      height: AppSize.toolbarHeight,
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
      child: Row(
        children: [
          _ToolButton(
            icon: Icons.note_add_outlined,
            tooltip: 'New theme (${mod}N)',
            onPressed: actions.newProject,
          ),
          _ToolButton(
            icon: Icons.folder_open_outlined,
            tooltip: 'Open… (${mod}O)',
            onPressed: actions.open,
          ),
          const _ToolDivider(),
          _ToolButton(
            icon: Icons.undo,
            tooltip: 'Undo (${mod}Z)',
            onPressed: canUndo ? doc.undo : null,
          ),
          _ToolButton(
            icon: Icons.redo,
            tooltip: mac ? 'Redo (⇧⌘Z)' : 'Redo (Ctrl+Y)',
            onPressed: canRedo ? doc.redo : null,
          ),
          const Spacer(),
          if (!inlinePreview)
            _ToolButton(
              icon: Icons.smartphone,
              tooltip: 'Preview',
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) =>
                    const Dialog(child: SizedBox(width: 380, height: 720, child: PreviewPanel())),
              ),
            ),
          const SizedBox(width: Gap.md),
          OutlinedButton.icon(
            onPressed: onSave,
            icon: const Icon(Icons.save_outlined, size: AppSize.iconSize),
            label: Text('Save  ${mod}S'),
          ),
          const SizedBox(width: Gap.md),
          ElevatedButton.icon(
            onPressed: () => ref.read(studioSectionProvider.notifier).show(StudioSection.export),
            icon: const Icon(Icons.ios_share, size: AppSize.iconSize),
            label: const Text('Export'),
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: AppSize.iconSize),
      style: IconButton.styleFrom(
        minimumSize: const Size(AppSize.buttonHeight, AppSize.buttonHeight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
    );
  }
}

class _ToolDivider extends StatelessWidget {
  const _ToolDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 20,
    margin: const EdgeInsets.symmetric(horizontal: Gap.md),
    color: Theme.of(context).colorScheme.outline,
  );
}

// endregion

// region compact

class _CompactLayout extends ConsumerWidget {
  const _CompactLayout({
    required this.section,
    required this.body,
    required this.actions,
    required this.onSave,
  });

  final StudioSection section;
  final Widget body;
  final StudioActions actions;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (name, dirty, canUndo, canRedo) = ref.watch(
      studioDocumentProvider.select((d) => (d.project.name, d.dirty, d.canUndo, d.canRedo)),
    );
    final errors = ref.watch(validationProvider.select((v) => v.where((i) => i.isError).length));
    final doc = ref.read(studioDocumentProvider.notifier);
    final sections = ref.read(studioSectionProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(
                name.trim().isEmpty ? 'Untitled theme' : name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (dirty)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsetsDirectional.only(start: Gap.md),
                decoration: const BoxDecoration(color: AppColors.warning, shape: BoxShape.circle),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: canUndo ? doc.undo : null,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: canRedo ? doc.redo : null,
            icon: const Icon(Icons.redo),
          ),
          IconButton(
            tooltip: 'Preview',
            icon: const Icon(Icons.smartphone),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) =>
                  const Dialog(child: SizedBox(width: 380, height: 720, child: PreviewPanel())),
            ),
          ),
          IconButton(
            tooltip: errors == 0 ? 'Check & export' : '$errors problem(s)',
            icon: Badge(
              isLabelVisible: errors > 0,
              label: Text('$errors'),
              child: const Icon(Icons.task_alt),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Check & export')),
                  body: const ExportScreen(),
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'File',
            onSelected: (v) {
              switch (v) {
                case 'new':
                  actions.newProject();
                case 'open':
                  actions.open();
                default:
                  onSave();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'new', child: Text('New theme')),
              PopupMenuItem(value: 'open', child: Text('Open…')),
              PopupMenuItem(value: 'save', child: Text('Save .hztheme…')),
            ],
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: StudioScreen._compactSections.indexOf(section),
        onDestinationSelected: (i) => sections.show(StudioScreen._compactSections[i]),
        destinations: [
          for (final s in StudioScreen._compactSections)
            NavigationDestination(
              icon: Icon(s.icon),
              selectedIcon: Icon(s.selectedIcon),
              label: s.label,
            ),
        ],
      ),
    );
  }
}

// endregion
