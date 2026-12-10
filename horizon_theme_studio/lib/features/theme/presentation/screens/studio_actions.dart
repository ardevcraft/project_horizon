import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/file_service.dart';
import '../../data/dtos/theme_manifest_dto.dart';
import '../../domain/entities/theme_project.dart';
import '../../domain/entities/validation_issue.dart';
import '../../domain/repositories/theme_package_repository.dart';
import '../providers/studio_document_notifier.dart';
import '../providers/theme_providers.dart';

/// New / open / save, with the dialogs and messages around them.
class StudioActions {
  const StudioActions(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  StudioDocumentNotifier get _doc => ref.read(studioDocumentProvider.notifier);

  Future<void> newProject() async {
    if (!await _confirmDiscard()) return;
    final author = ref.read(studioDocumentProvider).project.author;
    _doc.newProject(author: author);
  }

  Future<void> open() async {
    if (!await _confirmDiscard()) return;
    final files = await ref.read(fileServiceProvider).pick(
      extensions: const [ThemeManifestDto.extension, 'zip'],
      title: 'Open a theme',
    );
    if (files.isEmpty || !context.mounted) return;
    await openBytes(files.first);
  }

  /// Opens a dropped `.hztheme`, asking first if there are unsaved changes.
  Future<void> openDropped(PickedFile file) async {
    if (!await _confirmDiscard() || !context.mounted) return;
    await openBytes(file);
  }

  /// Opens a picked or dropped `.hztheme`.
  Future<void> openBytes(PickedFile file) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _doc.open(file.name, file.bytes);
      messenger.showSnackBar(SnackBar(content: Text('Opened ${file.name}')));
    } on ThemeFormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Couldn\'t open ${file.name}: ${e.message}')));
    }
  }

  /// Saves as a `.hztheme`. Returns `true` when written.
  Future<bool> save({void Function(IssueSection section)? onFix}) async {
    final issues = ref.read(validationProvider);
    final errors = issues.where((i) => i.isError).toList();
    if (errors.isNotEmpty) {
      final proceed = await _confirmErrors(errors, onFix);
      if (proceed != true) return false;
    }
    if (!context.mounted) return false;
    final messenger = ScaffoldMessenger.of(context);
    final document = ref.read(studioDocumentProvider);
    final files = ref.read(fileServiceProvider);
    final doc = _doc;
    final suggested = document.fileName ?? _fileNameFor(document.project);
    final bytes = await doc.pack();
    final target = await files.save(
      fileName: suggested,
      bytes: bytes,
      title: 'Save theme',
    );
    if (target == null) return false;
    final name = target.split(RegExp(r'[/\\]')).last;
    doc.markSaved(name.endsWith('.${ThemeManifestDto.extension}') ? name : suggested);
    messenger.showSnackBar(SnackBar(content: Text('Saved $name')));
    return true;
  }

  static String _fileNameFor(ThemeProject p) {
    final base = slug(p.name).isEmpty ? 'theme' : slug(p.name);
    return '$base.${ThemeManifestDto.extension}';
  }

  Future<bool> _confirmDiscard() async {
    if (!ref.read(studioDocumentProvider).dirty) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard unsaved changes?'),
        content: const Text('The current theme has changes that haven\'t been saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
        ],
      ),
    );
    return result ?? false;
  }

  Future<bool?> _confirmErrors(List<ValidationIssue> errors, void Function(IssueSection)? onFix) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error_outline),
        title: Text(errors.length == 1 ? '1 problem to fix' : '${errors.length} problems to fix'),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text('HorizonLauncher will drop or reject these parts of the theme:'),
              const SizedBox(height: 8),
              for (final e in errors.take(8))
                ListTile(dense: true, leading: const Icon(Icons.close, size: 18), title: Text(e.message)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save anyway')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, false);
              onFix?.call(errors.first.section);
            },
            child: const Text('Fix'),
          ),
        ],
      ),
    );
  }
}
