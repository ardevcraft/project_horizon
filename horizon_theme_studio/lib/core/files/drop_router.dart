import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'file_service.dart';

typedef DropHandler = Future<void> Function(List<PickedFile> files);

/// Coordinates the single window-level drop target (desktop).
///
/// There is deliberately one `DropTarget` for the whole window: nested
/// targets would all receive the same drop. Instead:
/// * a dialog that accepts files sets [overrideHandler] while it's open, and
///   gets every drop first;
/// * widgets that accept a drop at their position (icon tiles) register
///   their context, and [keyAt] finds which one is under the pointer.
class DropRouter {
  DropHandler? overrideHandler;
  final _targets = <String, BuildContext>{};

  void register(String key, BuildContext context) => _targets[key] = context;

  void unregister(String key, BuildContext context) {
    if (identical(_targets[key], context)) _targets.remove(key);
  }

  /// Key of the registered widget under [globalPosition], if any.
  String? keyAt(Offset globalPosition) {
    for (final e in _targets.entries) {
      if (!e.value.mounted) continue;
      final box = e.value.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.contains(globalPosition)) return e.key;
    }
    return null;
  }
}

final dropRouterProvider = Provider<DropRouter>((ref) => DropRouter());

/// Key of the drop target currently under a dragged file, for highlighting.
class DropHoverNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void hover(String? key) {
    if (state != key) state = key;
  }
}

final dropHoverProvider = NotifierProvider<DropHoverNotifier, String?>(DropHoverNotifier.new);
