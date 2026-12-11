import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/validation_issue.dart';
import '../../domain/usecases/validate_theme.dart';
import '../providers/studio_document_notifier.dart';
import '../providers/studio_section_provider.dart';
import '../providers/theme_providers.dart';
import 'studio_actions.dart';

/// Validation report and the export button.
class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issues = ref.watch(validationProvider);
    final p = ref.watch(studioDocumentProvider.select((d) => d.project));
    final errors = issues.where((i) => i.isError).toList();
    final warnings = issues.where((i) => !i.isError).toList();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final rawBytes = [
      for (final a in p.icons.values) a.bytes.length,
      if (p.clockFont != null) p.clockFont!.bytes.length,
      if (p.labelFont != null) p.labelFont!.bytes.length,
      for (final w in p.wallpapers) w.image.bytes.length + (w.thumb?.bytes.length ?? 0),
      if (p.preview != null) p.preview!.bytes.length,
    ].fold<int>(0, (a, b) => a + b);

    void goTo(IssueSection s) {
      ref.read(studioSectionProvider.notifier).show(StudioSection.forIssue(s));
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    }

    return PageBody(
      title: 'Check & export',
      subtitle: 'Checked against HorizonLauncher\'s import rules before you share the theme.',
      children: [
      Card(
        color: errors.isEmpty ? scheme.primaryContainer : scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(Gap.l),
          child: Row(
            children: [
              Icon(
                errors.isEmpty ? Icons.check_circle : Icons.error,
                size: 40,
                color: errors.isEmpty ? scheme.onPrimaryContainer : scheme.onErrorContainer,
              ),
              const SizedBox(width: Gap.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      errors.isEmpty ? 'Ready to export' : '${errors.length} problem${errors.length == 1 ? '' : 's'} to fix',
                      style: text.titleLarge,
                    ),
                    Text(
                      errors.isEmpty
                          ? (warnings.isEmpty ? 'HorizonLauncher will install everything in this theme.' : '${warnings.length} note(s) below.')
                          : 'HorizonLauncher would reject or drop parts of this theme.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ElevatedButton.icon(
          onPressed: () => StudioActions(context, ref).save(onFix: goTo),
          icon: const Icon(Icons.ios_share),
          label: const Text('Export .hztheme'),
        ),
      ),
      if (issues.isNotEmpty)
        SectionCard(
          title: 'Report',
          children: [
            for (final i in [...errors, ...warnings])
              ListTile(
                leading: Icon(
                  i.isError ? Icons.error_outline : Icons.info_outline,
                  color: i.isError ? scheme.error : scheme.onSurfaceVariant,
                ),
                title: Text(i.message),
                trailing: TextButton(onPressed: () => goTo(i.section), child: const Text('Go to')),
              ),
          ],
        ),
      SectionCard(
        title: 'Summary',
        children: [
          ListTile(dense: true, title: const Text('Theme id'), trailing: Text(p.effectiveId.isEmpty ? '(random)' : p.effectiveId)),
          ListTile(dense: true, title: const Text('Icons'), trailing: Text('${p.icons.length} / ${PackLimits.maxIcons}')),
          ListTile(dense: true, title: const Text('Wallpapers'), trailing: Text('${p.wallpapers.length} / ${PackLimits.maxWallpapers}')),
          ListTile(
            dense: true,
            title: const Text('Content size'),
            subtitle: const Text('Before zip compression; the limit is 96 MB'),
            trailing: Text(formatBytes(rawBytes)),
          ),
        ],
      ),
      SectionCard(
        title: 'Installing on a phone',
        children: const [
          ListTile(
            leading: Icon(Icons.phone_android),
            title: Text('Copy the .hztheme to the phone, then import it from HorizonLauncher\'s theme settings.'),
          ),
        ],
      ),
      ],
    );
  }
}
