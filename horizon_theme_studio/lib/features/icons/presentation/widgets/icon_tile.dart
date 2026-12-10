import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/entities/app_entry.dart';
import '../../../theme/domain/entities/style_config.dart';
import '../../../theme/domain/entities/theme_project.dart';
import '../../../theme/presentation/widgets/icon_shape.dart';

/// One app in the icon grid: artwork (dimmed when the theme has none),
/// label and key.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.app,
    required this.asset,
    required this.shape,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final AppEntry app;
  final ThemeAsset? asset;
  final IconShape? shape;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final has = asset != null;

    final Widget art = has
        ? IconShapeClip(
            shape: shape,
            child: Image.memory(asset!.bytes, cacheWidth: 144, gaplessPlayback: true, fit: BoxFit.contain),
          )
        : Opacity(
            opacity: 0.4,
            child: app.icon != null
                ? Image.memory(app.icon!, cacheWidth: 144, gaplessPlayback: true)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        app.label.isEmpty ? '?' : app.label.characters.first.toUpperCase(),
                        style: text.headlineSmall,
                      ),
                    ),
                  ),
          );

    return Semantics(
      button: true,
      selected: selected,
      label: '${app.label}, ${has ? 'has a theme icon' : 'no theme icon'}',
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          onSecondaryTap: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(child: ExcludeSemantics(child: art)),
                      if (!has)
                        PositionedDirectional(
                          end: 0,
                          bottom: 0,
                          child: Icon(Icons.add_circle, size: 20, color: scheme.primary),
                        ),
                      if (selected)
                        PositionedDirectional(
                          start: 0,
                          top: 0,
                          child: Icon(Icons.check_circle, size: 20, color: scheme.primary),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(app.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelMedium),
                Text(
                  app.key,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
