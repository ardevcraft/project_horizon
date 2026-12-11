import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../files/drop_router.dart';

/// Registers [child] as a drop target named [dropKey] with the window-level
/// drop router, and tells the builder whether a dragged file is over it.
class DropSlot extends ConsumerStatefulWidget {
  const DropSlot({super.key, required this.dropKey, required this.builder});

  final String dropKey;
  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  ConsumerState<DropSlot> createState() => _DropSlotState();
}

class _DropSlotState extends ConsumerState<DropSlot> {
  late final DropRouter _router = ref.read(dropRouterProvider);

  @override
  void initState() {
    super.initState();
    _router.register(widget.dropKey, context);
  }

  @override
  void didUpdateWidget(DropSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dropKey != widget.dropKey) {
      _router.unregister(oldWidget.dropKey, context);
      _router.register(widget.dropKey, context);
    }
  }

  @override
  void dispose() {
    _router.unregister(widget.dropKey, context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hovered = ref.watch(dropHoverProvider.select((k) => k == widget.dropKey));
    return widget.builder(context, hovered);
  }
}
