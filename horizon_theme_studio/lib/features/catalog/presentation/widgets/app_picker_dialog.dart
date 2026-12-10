import 'package:material_ui/material_ui.dart';

import '../../../theme/domain/usecases/validate_theme.dart';
import '../../domain/entities/app_entry.dart';

/// Searches [apps] by name or package; a typed `package` or
/// `package/activity` can be used directly. Returns `null` on cancel.
Future<AppEntry?> showAppPicker(BuildContext context, List<AppEntry> apps, {String title = 'Choose an app'}) {
  return showDialog<AppEntry>(
    context: context,
    builder: (_) => _AppPickerDialog(apps: apps, title: title),
  );
}

class _AppPickerDialog extends StatefulWidget {
  const _AppPickerDialog({required this.apps, required this.title});

  final List<AppEntry> apps;
  final String title;

  @override
  State<_AppPickerDialog> createState() => _AppPickerDialogState();
}

class _AppPickerDialogState extends State<_AppPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final results = q.isEmpty
        ? widget.apps
        : widget.apps
            .where((a) => a.label.toLowerCase().contains(q) || a.key.toLowerCase().contains(q))
            .toList();
    final typed = _query.trim();
    final custom = isValidIconKey(typed) && !widget.apps.any((a) => a.key == typed);

    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: 460,
        height: 520,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search, or type a package like com.example.app',
              ),
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (_) {
                if (custom) Navigator.pop(context, _customEntry(typed));
              },
            ),
            const SizedBox(height: 8),
            if (custom)
              ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: Text('Use "$typed"'),
                subtitle: const Text('Custom package or package/activity'),
                onTap: () => Navigator.pop(context, _customEntry(typed)),
              ),
            Expanded(
              child: results.isEmpty && !custom
                  ? const Center(child: Text('No apps match. Type a full package name to add it.'))
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final app = results[i];
                        return ListTile(
                          leading: SizedBox.square(
                            dimension: 36,
                            child: app.icon != null
                                ? Image.memory(app.icon!, gaplessPlayback: true)
                                : CircleAvatar(child: Text(app.label.isEmpty ? '?' : app.label[0])),
                          ),
                          title: Text(app.label),
                          subtitle: Text(app.key, maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: app.source == AppSource.installed
                              ? const Tooltip(message: 'Installed', child: Icon(Icons.phone_android, size: 18))
                              : null,
                          onTap: () => Navigator.pop(context, app),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    );
  }

  static AppEntry _customEntry(String key) {
    final slash = key.indexOf('/');
    final pkg = slash < 0 ? key : key.substring(0, slash);
    return AppEntry(
      label: pkg.split('.').last,
      packageName: pkg,
      activity: slash < 0 ? null : key.substring(slash + 1),
      source: AppSource.custom,
    );
  }
}
