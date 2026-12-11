import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/background.dart';
import '../../domain/repositories/theme_package_repository.dart';

import '../../domain/entities/style_config.dart';
import '../../domain/entities/theme_project.dart';
import 'theme_providers.dart';

/// The open document: the project plus where it came from and whether it has
/// unsaved changes.
class StudioDocument {
  const StudioDocument({
    required this.project,
    this.fileName,
    this.dirty = false,
    this.canUndo = false,
    this.canRedo = false,
  });

  final ThemeProject project;

  /// Name of the `.hztheme` it was opened from or last saved as.
  final String? fileName;
  final bool dirty;
  final bool canUndo;
  final bool canRedo;
}

class StudioDocumentNotifier extends Notifier<StudioDocument> {
  static const _historyLimit = 100;
  final _undo = <ThemeProject>[];
  final _redo = <ThemeProject>[];

  @override
  StudioDocument build() => StudioDocument(project: ThemeProject.blank());

  // region document

  void newProject({String author = ''}) {
    _lastCoalesceKey = null;
    _undo.clear();
    _redo.clear();
    state = StudioDocument(project: ThemeProject.blank(author: author));
  }

  /// Opens a pack off the UI thread. Throws `ThemeFormatException` if it
  /// can't be read; the current document is untouched in that case.
  Future<void> open(String fileName, Uint8List bytes) async {
    final project = await runInBackground(_openPack, (ref.read(themePackageRepositoryProvider), bytes));
    if (!ref.mounted) return;
    _undo.clear();
    _redo.clear();
    _lastCoalesceKey = null;
    state = StudioDocument(project: project, fileName: fileName);
  }

  /// Builds the `.hztheme` bytes off the UI thread.
  Future<Uint8List> pack() {
    return runInBackground(_packProject, (ref.read(themePackageRepositoryProvider), state.project));
  }

  void markSaved(String fileName) {
    state = StudioDocument(
      project: state.project,
      fileName: fileName,
      canUndo: state.canUndo,
      canRedo: state.canRedo,
    );
  }

  void undo() {
    if (_undo.isEmpty) return;
    _lastCoalesceKey = null;
    _redo.add(state.project);
    _publish(_undo.removeLast());
  }

  void redo() {
    if (_redo.isEmpty) return;
    _undo.add(state.project);
    _publish(_redo.removeLast());
  }

  // endregion

  // region edits

  /// Text edits to the same field within a second become one undo step.
  void updateDetails({String? name, String? author, String? id, String? version, String? description}) {
    final field = name != null
        ? 'name'
        : author != null
            ? 'author'
            : id != null
                ? 'id'
                : version != null
                    ? 'version'
                    : 'description';
    _edit(
      state.project.copyWith(name: name, author: author, id: id, version: version, description: description),
      coalesceKey: 'details.$field',
    );
  }

  void setIcons(Map<String, ThemeAsset> updates) {
    if (updates.isEmpty) return;
    _edit(state.project.copyWith(icons: {...state.project.icons, ...updates}));
  }

  void removeIcons(Iterable<String> keys) {
    final remove = keys.toSet();
    if (remove.isEmpty) return;
    _edit(state.project.copyWith(icons: {
      for (final e in state.project.icons.entries)
        if (!remove.contains(e.key)) e.key: e.value,
    }));
  }

  /// Moves an icon to a new key (for example, adding `/activity`).
  void renameIcon(String from, String to) {
    final key = to.trim();
    final asset = state.project.icons[from];
    if (asset == null || key.isEmpty || key == from) return;
    final icons = {...state.project.icons}..remove(from);
    icons[key] = asset;
    _edit(state.project.copyWith(icons: icons));
  }

  /// Pass [coalesceKey] for continuous input (sliders) so one drag is one
  /// undo step.
  void updateStyle(StyleConfig Function(StyleConfig style) change, {String? coalesceKey}) {
    _edit(state.project.copyWith(style: change(state.project.style)), coalesceKey: coalesceKey);
  }

  void updateClock(ClockStyle Function(ClockStyle clock) change, {String? coalesceKey}) {
    updateStyle((s) => s.copyWith(clock: change(s.clock ?? const ClockStyle())), coalesceKey: coalesceKey);
  }

  void setClockFont(ThemeAsset? font) => _edit(state.project.copyWith(clockFont: () => font));

  void setLabelFont(ThemeAsset? font) => _edit(state.project.copyWith(labelFont: () => font));

  void setPreview(ThemeAsset? preview) => _edit(state.project.copyWith(preview: () => preview));

  void addWallpapers(List<ThemeWallpaperItem> items) {
    if (items.isEmpty) return;
    _edit(state.project.copyWith(wallpapers: [...state.project.wallpapers, ...items]));
  }

  void updateWallpaper(int index, ThemeWallpaperItem item) {
    final list = [...state.project.wallpapers];
    if (index < 0 || index >= list.length) return;
    list[index] = item;
    _edit(state.project.copyWith(wallpapers: list));
  }

  void removeWallpaper(int index) {
    final list = [...state.project.wallpapers];
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    _edit(state.project.copyWith(wallpapers: list));
  }

  /// Moves the wallpaper at [from] so it ends up at index [to].
  void moveWallpaper(int from, int to) {
    final list = [...state.project.wallpapers];
    if (from < 0 || from >= list.length || to < 0 || to >= list.length || from == to) return;
    final item = list.removeAt(from);
    list.insert(to, item);
    _edit(state.project.copyWith(wallpapers: list));
  }

  // endregion

  String? _lastCoalesceKey;
  DateTime _lastEditAt = DateTime(0);

  void _edit(ThemeProject next, {String? coalesceKey}) {
    final now = DateTime.now();
    final merge = coalesceKey != null &&
        coalesceKey == _lastCoalesceKey &&
        now.difference(_lastEditAt) < const Duration(seconds: 1) &&
        _undo.isNotEmpty;
    if (!merge) {
      _undo.add(state.project);
      if (_undo.length > _historyLimit) _undo.removeAt(0);
    }
    _lastCoalesceKey = coalesceKey;
    _lastEditAt = now;
    _redo.clear();
    _publish(next);
  }

  void _publish(ThemeProject project) {
    state = StudioDocument(
      project: project,
      fileName: state.fileName,
      dirty: true,
      canUndo: _undo.isNotEmpty,
      canRedo: _redo.isNotEmpty,
    );
  }
}

// Top-level so the background isolate receives only the bytes / project.
ThemeProject _openPack((ThemePackageRepository, Uint8List) a) => a.$1.open(a.$2);
Uint8List _packProject((ThemePackageRepository, ThemeProject) a) => a.$1.pack(a.$2);

final studioDocumentProvider =
    NotifierProvider<StudioDocumentNotifier, StudioDocument>(StudioDocumentNotifier.new);
