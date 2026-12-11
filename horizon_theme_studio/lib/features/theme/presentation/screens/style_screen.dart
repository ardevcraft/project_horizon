import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/style_config.dart';
import '../providers/studio_document_notifier.dart';
import '../widgets/icon_shape.dart';
import '../widgets/override_tile.dart';

class StyleScreen extends ConsumerWidget {
  const StyleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(studioDocumentProvider.select((d) => d.project.style));
    final doc = ref.read(studioDocumentProvider.notifier);
    void set(StyleConfig Function(StyleConfig) change, {String? drag}) => doc.updateStyle(change, coalesceKey: drag);

    return PageBody(
      title: 'Style',
      subtitle: 'Each setting is optional. Leave one off and users keep their own choice.',
      children: [
      SectionCard(
        title: 'Icons',
        children: [
          OverrideTile(
            title: 'Icon shape',
            isSet: s.iconShape != null,
            onSetChanged: (on) => set((x) => x.copyWith(iconShape: on ? IconShape.squircle : null)),
            control: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final shape in IconShape.values)
                ChoiceChip(
                  avatar: _ShapeSwatch(shape: shape),
                  label: Text(shape.label),
                  selected: s.iconShape == shape,
                  onSelected: (_) => set((x) => x.copyWith(iconShape: shape)),
                ),
            ]),
          ),
          OverrideTile(
            title: 'Icon size',
            isSet: s.iconSizePercent != null,
            onSetChanged: (on) => set((x) => x.copyWith(iconSizePercent: on ? 100 : null)),
            control: LabeledSlider(
              value: (s.iconSizePercent ?? 100).toDouble(),
              min: StyleLimits.minIconSize.toDouble(),
              max: StyleLimits.maxIconSize.toDouble(),
              divisions: (StyleLimits.maxIconSize - StyleLimits.minIconSize) ~/ 5,
              format: (v) => '${v.round()}%',
              onChanged: (v) => set((x) => x.copyWith(iconSizePercent: v.round()), drag: 'iconSize'),
            ),
          ),
          OverrideTile(
            title: 'Themed icons',
            subtitle: 'Android\'s monochrome themed icons, where apps provide them',
            isSet: s.themedIcons != null,
            onSetChanged: (on) => set((x) => x.copyWith(themedIcons: on ? true : null)),
            control: OnOffSelector(
              value: s.themedIcons ?? true,
              onChanged: (v) => set((x) => x.copyWith(themedIcons: v)),
            ),
          ),
          OverrideTile(
            title: 'App labels',
            isSet: s.showLabels != null,
            onSetChanged: (on) => set((x) => x.copyWith(showLabels: on ? true : null)),
            control: OnOffSelector(
              value: s.showLabels ?? true,
              onLabel: 'Show',
              offLabel: 'Hide',
              onChanged: (v) => set((x) => x.copyWith(showLabels: v)),
            ),
          ),
        ],
      ),
      SectionCard(
        title: 'Home & drawer',
        children: [
          OverrideTile(
            title: 'Dock background',
            isSet: s.showDockBackground != null,
            onSetChanged: (on) => set((x) => x.copyWith(showDockBackground: on ? true : null)),
            control: OnOffSelector(
              value: s.showDockBackground ?? true,
              onLabel: 'Show',
              offLabel: 'Hide',
              onChanged: (v) => set((x) => x.copyWith(showDockBackground: v)),
            ),
          ),
          OverrideTile(
            title: 'Drawer background opacity',
            isSet: s.drawerOpacity != null,
            onSetChanged: (on) => set((x) => x.copyWith(drawerOpacity: on ? 90 : null)),
            control: LabeledSlider(
              value: (s.drawerOpacity ?? 90).toDouble(),
              min: 0,
              max: 100,
              divisions: 20,
              format: (v) => '${v.round()}%',
              onChanged: (v) => set((x) => x.copyWith(drawerOpacity: v.round()), drag: 'drawerOpacity'),
            ),
          ),
          OverrideTile(
            title: 'Light or dark',
            subtitle: 'Launcher panels, drawer and settings',
            isSet: s.themeMode != null,
            onSetChanged: (on) => set((x) => x.copyWith(themeMode: on ? LauncherThemeMode.system : null)),
            control: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SegmentedButton<LauncherThemeMode>(
                showSelectedIcon: false,
                segments: [
                  for (final m in LauncherThemeMode.values) ButtonSegment(value: m, label: Text(m.label)),
                ],
                selected: {s.themeMode ?? LauncherThemeMode.system},
                onSelectionChanged: (v) => set((x) => x.copyWith(themeMode: v.first)),
              ),
            ),
          ),
        ],
      ),
      SectionCard(
        title: 'Blur',
        children: [
          OverrideTile(
            title: 'Blur behind dock & folders',
            isSet: s.blurHome != null,
            onSetChanged: (on) => set((x) => x.copyWith(blurHome: on ? true : null)),
            control: OnOffSelector(value: s.blurHome ?? true, onChanged: (v) => set((x) => x.copyWith(blurHome: v))),
          ),
          OverrideTile(
            title: 'Blur behind the app drawer',
            isSet: s.blurDrawer != null,
            onSetChanged: (on) => set((x) => x.copyWith(blurDrawer: on ? true : null)),
            control: OnOffSelector(value: s.blurDrawer ?? true, onChanged: (v) => set((x) => x.copyWith(blurDrawer: v))),
          ),
          OverrideTile(
            title: 'Blur strength',
            isSet: s.blurRadius != null,
            onSetChanged: (on) => set((x) => x.copyWith(blurRadius: on ? 28 : null)),
            control: LabeledSlider(
              value: (s.blurRadius ?? 28).toDouble(),
              min: StyleLimits.minBlur.toDouble(),
              max: StyleLimits.maxBlur.toDouble(),
              divisions: StyleLimits.maxBlur - StyleLimits.minBlur,
              format: (v) => '${v.round()} dp',
              onChanged: (v) => set((x) => x.copyWith(blurRadius: v.round()), drag: 'blurRadius'),
            ),
          ),
        ],
      ),
      ],
    );
  }
}

class _ShapeSwatch extends StatelessWidget {
  const _ShapeSwatch({required this.shape});
  final IconShape shape;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox.square(
      dimension: 18,
      child: shape == IconShape.system
          ? Icon(Icons.auto_awesome, size: 16, color: color)
          : IconShapeClip(shape: shape, child: ColoredBox(color: color)),
    );
  }
}
