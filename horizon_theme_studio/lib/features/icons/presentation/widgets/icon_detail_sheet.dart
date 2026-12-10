import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../catalog/domain/entities/app_entry.dart';
import '../../../theme/domain/entities/theme_project.dart';
import '../../../theme/domain/usecases/validate_theme.dart';
import '../../../theme/presentation/providers/studio_document_notifier.dart';
import '../../../theme/presentation/widgets/icon_shape.dart';
import '../providers/icon_import_flows.dart';

/// Everything you can do with one app's icon.
class IconDetailSheet extends ConsumerWidget {
  const IconDetailSheet({super.key, required this.app, required this.flows});

  final AppEntry app;

  /// Bound to the Icons screen, which outlives this sheet.
  final IconImportFlows flows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asset = ref.watch(studioDocumentProvider.select((d) => d.project.icons[app.key]));
    final shape = ref.watch(studioDocumentProvider.select((d) => d.project.style.iconShape));
    final doc = ref.read(studioDocumentProvider.notifier);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.xl, 0, Gap.xl, Gap.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 96,
                  child: asset != null
                      ? IconShapeClip(shape: shape, child: Image.memory(asset.bytes, gaplessPlayback: true))
                      : Opacity(
                          opacity: 0.4,
                          child: app.icon != null
                              ? Image.memory(app.icon!)
                              : const Icon(Icons.image_not_supported_outlined, size: 48),
                        ),
                ),
                const SizedBox(width: Gap.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.label, style: text.titleLarge),
                      SelectableText(app.key, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(
                        asset == null
                            ? 'No theme icon yet'
                            : '${asset.extension.toUpperCase()} · ${formatBytes(asset.bytes.length)}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.l),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text(asset == null ? 'Choose image…' : 'Replace image…'),
              onTap: () {
                Navigator.pop(context);
                flows.replaceIcon(app);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const Text('Generate…'),
              onTap: () {
                Navigator.pop(context);
                flows.generate([app], title: 'Icon for ${app.label}');
              },
            ),
            if (app.icon != null)
              ListTile(
                leading: const Icon(Icons.phone_android),
                title: const Text('Use the app\'s current icon'),
                onTap: () {
                  doc.setIcons({app.key: ThemeAsset(bytes: app.icon!, extension: 'png')});
                  Navigator.pop(context);
                },
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Change key…'),
              subtitle: const Text('Target a specific activity, or fix the package name'),
              enabled: asset != null,
              onTap: () async {
                final key = await _askKey(context, app.key);
                if (key == null || !context.mounted) return;
                doc.renameIcon(app.key, key);
                Navigator.pop(context);
              },
            ),
            if (asset != null)
              ListTile(
                leading: Icon(Icons.delete_outline, color: scheme.error),
                title: Text('Remove icon', style: TextStyle(color: scheme.error)),
                onTap: () {
                  doc.removeIcons([app.key]);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  static Future<String?> _askKey(BuildContext context, String current) {
    return showDialog<String>(context: context, builder: (_) => _KeyDialog(current: current));
  }
}

class _KeyDialog extends StatefulWidget {
  const _KeyDialog({required this.current});
  final String current;

  @override
  State<_KeyDialog> createState() => _KeyDialogState();
}

class _KeyDialogState extends State<_KeyDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.text.trim();
    final valid = isValidIconKey(value);
    return AlertDialog(
      title: const Text('Icon key'),
      content: SizedBox(
        width: 460,
        child: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'package or package/activity',
            helperText: 'e.g. com.android.chrome/com.google.android.apps.chrome.Main',
            errorText: value.isEmpty || valid ? null : 'Doesn\'t look like a package name',
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: valid ? () => Navigator.pop(context, value) : null, child: const Text('Save')),
      ],
    );
  }
}
