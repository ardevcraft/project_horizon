import 'package:material_ui/material_ui.dart';

import '../../../../core/files/file_service.dart';
import '../../../catalog/domain/entities/app_entry.dart';
import '../../../catalog/presentation/widgets/app_picker_dialog.dart';
import '../../domain/usecases/match_icon_files.dart';

class MatchReviewResult {
  const MatchReviewResult(this.matches, {required this.replaceExisting});
  final List<IconMatch> matches;
  final bool replaceExisting;
}

/// Shows how each icon file was matched to an app and lets the user fix or
/// skip matches before importing.
Future<MatchReviewResult?> showMatchReview(
  BuildContext context, {
  required List<PickedFile> files,
  required List<IconMatch> matches,
  required List<AppEntry> apps,
  required Set<String> existingKeys,
}) {
  return showDialog<MatchReviewResult>(
    context: context,
    builder: (_) => _MatchReviewDialog(files: files, matches: matches, apps: apps, existingKeys: existingKeys),
  );
}

class _MatchReviewDialog extends StatefulWidget {
  const _MatchReviewDialog({
    required this.files,
    required this.matches,
    required this.apps,
    required this.existingKeys,
  });

  final List<PickedFile> files;
  final List<IconMatch> matches;
  final List<AppEntry> apps;
  final Set<String> existingKeys;

  @override
  State<_MatchReviewDialog> createState() => _MatchReviewDialogState();
}

class _MatchReviewDialogState extends State<_MatchReviewDialog> {
  late final List<IconMatch> _matches = [...widget.matches];
  bool _replace = true;
  bool _onlyUnmatched = false;

  @override
  Widget build(BuildContext context) {
    final matched = _matches.where((m) => m.isMatched).length;
    final scheme = Theme.of(context).colorScheme;
    final rows = [
      for (var i = 0; i < _matches.length; i++)
        if (!_onlyUnmatched || !_matches[i].isMatched) i,
    ];

    return AlertDialog(
      title: Text('Import ${widget.files.length} icon${widget.files.length == 1 ? '' : 's'}'),
      content: SizedBox(
        width: 620,
        height: 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$matched matched by file name, ${_matches.length - matched} need an app. '
              'Tap a row to change its app.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Row(
              children: [
                FilterChip(
                  label: const Text('Only unmatched'),
                  selected: _onlyUnmatched,
                  onSelected: (v) => setState(() => _onlyUnmatched = v),
                ),
                const Spacer(),
                const Text('Replace existing icons'),
                Switch(value: _replace, onChanged: (v) => setState(() => _replace = v)),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: rows.length,
                itemBuilder: (context, r) {
                  final i = rows[r];
                  final m = _matches[i];
                  final file = widget.files[i];
                  final exists = m.key != null && widget.existingKeys.contains(m.key);
                  return ListTile(
                    leading: SizedBox.square(
                      dimension: 40,
                      child: Image.memory(
                        file.bytes,
                        cacheWidth: 96,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                    title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      m.isMatched ? '${m.label} · ${m.key}${exists ? ' · has an icon' : ''}' : 'Not matched: skipped',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: m.isMatched ? null : scheme.error),
                    ),
                    trailing: m.isMatched
                        ? IconButton(
                            tooltip: 'Skip this file',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() => _matches[i] = m.withTarget(null, null)),
                          )
                        : const Icon(Icons.edit_outlined),
                    onTap: () async {
                      final app = await showAppPicker(context, widget.apps, title: 'App for ${file.name}');
                      if (app == null || !mounted) return;
                      setState(() => _matches[i] = IconMatch(
                            fileName: m.fileName,
                            kind: MatchKind.exactKey,
                            key: app.key,
                            label: app.label,
                          ));
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: matched == 0
              ? null
              : () => Navigator.pop(context, MatchReviewResult(_matches, replaceExisting: _replace)),
          child: Text('Import $matched'),
        ),
      ],
    );
  }
}
