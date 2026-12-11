import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/synced_text_field.dart';
import '../../domain/usecases/validate_theme.dart';
import '../providers/studio_document_notifier.dart';

class DetailsScreen extends ConsumerWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(studioDocumentProvider.select((d) => d.project));
    final doc = ref.read(studioDocumentProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return PageBody(
      title: 'Details',
      subtitle: 'Name, author and id shown in the launcher\'s theme gallery.',
      children: [
      SectionCard(
        title: 'Theme',
        subtitle: 'Shown in the launcher\'s theme gallery.',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.l),
            child: Column(
              children: [
                SyncedTextField(
                  label: 'Name',
                  value: p.name,
                  maxLength: PackLimits.maxName,
                  errorText: p.name.trim().isEmpty ? 'Required' : null,
                  onChanged: (v) => doc.updateDetails(name: v),
                ),
                const SizedBox(height: Gap.s),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SyncedTextField(
                        label: 'Author',
                        value: p.author,
                        maxLength: PackLimits.maxAuthor,
                        onChanged: (v) => doc.updateDetails(author: v),
                      ),
                    ),
                    const SizedBox(width: Gap.m),
                    Expanded(
                      child: SyncedTextField(
                        label: 'Version',
                        value: p.version,
                        maxLength: PackLimits.maxVersion,
                        onChanged: (v) => doc.updateDetails(version: v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.s),
                SyncedTextField(
                  label: 'Description',
                  value: p.description,
                  maxLines: 4,
                  maxLength: PackLimits.maxDescription,
                  onChanged: (v) => doc.updateDetails(description: v),
                ),
              ],
            ),
          ),
        ],
      ),
      SectionCard(
        title: 'Theme id',
        subtitle: 'Installing a theme with the same id replaces the older version, so keep it once published.',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.l),
            child: SyncedTextField(
              label: 'Id',
              value: p.id,
              hint: p.effectiveId.isEmpty ? 'author.theme-name' : p.effectiveId,
              helper: p.id.trim().isEmpty
                  ? (p.effectiveId.isEmpty ? 'Add a name to get an id' : 'Automatic: ${p.effectiveId}')
                  : 'Saved as ${p.effectiveId}',
              onChanged: (v) => doc.updateDetails(id: v),
            ),
          ),
          if (p.id.trim().isEmpty && p.effectiveId.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: Gap.s, top: Gap.xs),
                child: TextButton.icon(
                  onPressed: () => doc.updateDetails(id: p.effectiveId),
                  icon: const Icon(Icons.lock_outline, size: 18),
                  label: const Text('Lock this id'),
                ),
              ),
            ),
        ],
      ),
      SectionCard(
        title: 'What\'s in this theme',
        children: [
          _Stat(icon: Icons.apps, label: 'Icons', value: '${p.icons.length}'),
          _Stat(
            icon: Icons.font_download_outlined,
            label: 'Fonts',
            value: [if (p.clockFont != null) 'clock', if (p.labelFont != null) 'labels'].join(', ').ifEmpty('none'),
          ),
          _Stat(icon: Icons.wallpaper, label: 'Wallpapers', value: '${p.wallpapers.length}'),
          _Stat(icon: Icons.tune, label: 'Style settings', value: p.style.isEmpty ? 'none' : 'yes'),
          _Stat(
            icon: Icons.photo_size_select_actual_outlined,
            label: 'Gallery preview',
            value: p.preview == null ? 'none (add on Wallpapers)' : 'yes',
            color: p.preview == null ? scheme.onSurfaceVariant : null,
          ),
        ],
      ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value, this.color});

  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(value, style: TextStyle(color: color)),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
