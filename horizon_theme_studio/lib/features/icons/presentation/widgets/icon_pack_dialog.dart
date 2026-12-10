import 'package:material_ui/material_ui.dart';

import '../../../theme/domain/usecases/validate_theme.dart';
import '../../domain/entities/icon_pack.dart';

class IconPackImportOptions {
  const IconPackImportOptions({required this.byPackage, required this.onlyKnownApps, required this.replaceExisting});

  /// Key icons by package (all of the app's activities) rather than the
  /// exact component the pack lists.
  final bool byPackage;

  /// Import only apps that are installed or in the catalog.
  final bool onlyKnownApps;
  final bool replaceExisting;
}

Future<IconPackImportOptions?> showIconPackDialog(
  BuildContext context, {
  required String fileName,
  required IconPackContents pack,
  required int knownApps,
}) {
  return showDialog<IconPackImportOptions>(
    context: context,
    builder: (_) => _IconPackDialog(fileName: fileName, pack: pack, knownApps: knownApps),
  );
}

class _IconPackDialog extends StatefulWidget {
  const _IconPackDialog({required this.fileName, required this.pack, required this.knownApps});

  final String fileName;
  final IconPackContents pack;
  final int knownApps;

  @override
  State<_IconPackDialog> createState() => _IconPackDialogState();
}

class _IconPackDialogState extends State<_IconPackDialog> {
  bool _byPackage = true;
  late bool _onlyKnown = widget.pack.resolved > PackLimits.maxIcons;
  bool _replace = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.pack;
    final unresolved = p.entries.length - p.resolved;
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      icon: const Icon(Icons.inventory_2_outlined),
      title: Text('Import ${widget.fileName}'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${p.resolved} of ${p.entries.length} app icons found (from ${p.source}).', style: text.bodyLarge),
            if (unresolved > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '$unresolved use vector or adaptive drawables, which can\'t be used as pictures; they\'re skipped.',
                  style: text.bodySmall,
                ),
              ),
            if (p.resolved > PackLimits.maxIcons)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'The launcher reads at most ${PackLimits.maxIcons} icons per theme.',
                  style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('One icon per app'),
              subtitle: const Text('Key by package so the icon also covers apps that rename their activity.'),
              value: _byPackage,
              onChanged: (v) => setState(() => _byPackage = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Only apps I know'),
              subtitle: Text('Installed apps and the built-in catalog (${widget.knownApps} apps).'),
              value: _onlyKnown,
              onChanged: (v) => setState(() => _onlyKnown = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Replace icons I already have'),
              value: _replace,
              onChanged: (v) => setState(() => _replace = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: p.resolved == 0
              ? null
              : () => Navigator.pop(
                    context,
                    IconPackImportOptions(byPackage: _byPackage, onlyKnownApps: _onlyKnown, replaceExisting: _replace),
                  ),
          child: const Text('Import'),
        ),
      ],
    );
  }
}
