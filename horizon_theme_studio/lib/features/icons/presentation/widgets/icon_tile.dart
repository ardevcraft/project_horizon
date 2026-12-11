import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../catalog/domain/entities/app_entry.dart';
import '../../../theme/domain/entities/style_config.dart';
import '../../../theme/domain/entities/theme_project.dart';
import '../../../theme/presentation/widgets/icon_shape.dart';

/// One app in the icon grid: artwork (faded when the theme has none), label
/// and key. Highlights while a file is dragged over it.
class IconTile extends StatefulWidget {
  const IconTile({
    super.key,
    required this.app,
    required this.asset,
    required this.shape,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    this.dropHover = false,
  });

  final AppEntry app;
  final ThemeAsset? asset;
  final IconShape? shape;
  final bool selected;
  final bool dropHover;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  State<IconTile> createState() => _IconTileState();
}

class _IconTileState extends State<IconTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final app = widget.app;
    final asset = widget.asset;
    final has = asset != null;
    final active = widget.dropHover || widget.selected;

    final Widget art = asset != null
        ? IconShapeClip(
            shape: widget.shape,
            child: Image.memory(asset.bytes, cacheWidth: 144, gaplessPlayback: true, fit: BoxFit.contain),
          )
        : Opacity(
            opacity: 0.35,
            child: app.icon != null
                ? Image.memory(app.icon!, cacheWidth: 144, gaplessPlayback: true)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: scheme.outline),
                    ),
                    child: Center(
                      child: Text(
                        app.label.isEmpty ? '?' : app.label.characters.first.toUpperCase(),
                        style: text.titleLarge?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ),
          );

    return Semantics(
      button: true,
      selected: widget.selected,
      label: '${app.label}, ${has ? 'has a theme icon' : 'no theme icon'}',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: widget.dropHover
                ? scheme.primaryContainer
                : widget.selected
                    ? scheme.primaryContainer
                    : _hover
                        ? scheme.surfaceContainer
                        : scheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: active ? scheme.primary : scheme.outline,
              width: widget.dropHover ? 2 : 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onSecondaryTap: widget.onLongPress,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.md, Gap.lg, Gap.md, Gap.md),
                child: Column(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(child: ExcludeSemantics(child: art)),
                          if (widget.dropHover)
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.surface.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                                child: Icon(Icons.file_download_outlined, color: scheme.primary, size: 28),
                              ),
                            ),
                          if (widget.selected)
                            PositionedDirectional(
                              start: 0,
                              top: 0,
                              child: Icon(Icons.check_circle, size: 18, color: scheme.primary),
                            ),
                          if (!has && !widget.dropHover && _hover)
                            PositionedDirectional(
                              end: 0,
                              bottom: 0,
                              child: Icon(Icons.add_circle, size: 18, color: scheme.primary),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Gap.md),
                    Text(
                      app.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      app.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
