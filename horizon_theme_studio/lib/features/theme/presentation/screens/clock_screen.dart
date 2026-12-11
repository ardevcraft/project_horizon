import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/file_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/color_swatch_picker.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/style_config.dart';
import '../../domain/entities/theme_project.dart';
import '../../domain/usecases/validate_theme.dart';
import '../providers/font_providers.dart';
import '../providers/studio_document_notifier.dart';
import '../widgets/clock_preview.dart';
import '../widgets/override_tile.dart';

class ClockScreen extends ConsumerWidget {
  const ClockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(studioDocumentProvider.select((d) => d.project));
    final clock = project.style.clock;
    final fonts = ref.watch(themeFontFamiliesProvider).value ?? const ThemeFontFamilies();
    final doc = ref.read(studioDocumentProvider.notifier);
    final text = Theme.of(context).textTheme;
    void edit(ClockStyle Function(ClockStyle) change, {String? drag}) => doc.updateClock(change, coalesceKey: drag);

    return PageBody(
      title: 'Clock & fonts',
      subtitle: 'The home-screen clock widget and the fonts packed into the theme.',
      children: [
      SectionCard(
        title: 'Clock widget',
        children: [
          OverrideTile(
            title: 'Theme styles the clock',
            subtitle: 'Layout, font, color and behavior below',
            isSet: clock != null,
            onSetChanged: (on) => doc.updateStyle((s) => s.copyWith(clock: on ? const ClockStyle() : null)),
            control: clock == null
                ? const SizedBox.shrink()
                : _ClockControls(clock: clock, hasThemeFont: project.clockFont != null, fonts: fonts, edit: edit),
          ),
        ],
      ),
      SectionCard(
        title: 'Fonts',
        subtitle: 'TrueType (.ttf) or OpenType (.otf). Check the font\'s license allows sharing.',
        children: [
          _FontTile(
            title: 'Clock font',
            subtitle: 'Used when the clock font is set to "Theme font"',
            font: project.clockFont,
            family: fonts.clock,
            sample: '09:41',
            onPick: (a) {
              doc.setClockFont(a);
              if (clock != null) edit((c) => c.copyWith(font: ClockFont.theme));
            },
            onRemove: () {
              doc.setClockFont(null);
              if (clock?.font == ClockFont.theme) edit((c) => c.copyWith(font: ClockFont.sans));
            },
          ),
          const Divider(indent: Gap.l, endIndent: Gap.l),
          _FontTile(
            title: 'App label font',
            subtitle: 'Used for app names on the home screen and in the drawer',
            font: project.labelFont,
            family: fonts.labels,
            sample: 'Messages  Camera  Photos',
            onPick: doc.setLabelFont,
            onRemove: () => doc.setLabelFont(null),
          ),
          if (project.clockFont == null && clock?.font == ClockFont.theme)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, 0),
              child: Text(
                'The clock uses "Theme font" but no clock font is added, so the launcher falls back to Sans.',
                style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      ],
    );
  }
}

class _ClockControls extends StatelessWidget {
  const _ClockControls({required this.clock, required this.hasThemeFont, required this.fonts, required this.edit});

  final ClockStyle clock;
  final bool hasThemeFont;
  final ThemeFontFamilies fonts;
  final void Function(ClockStyle Function(ClockStyle), {String? drag}) edit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget label(String s) => Padding(
          padding: const EdgeInsets.only(top: Gap.l, bottom: Gap.s),
          child: Text(s, style: text.labelLarge),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 180,
          padding: const EdgeInsets.all(Gap.l),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(colors: [Color(0xFF203A43), Color(0xFF2C5364)]),
          ),
          child: ClockPreview(
            style: clock,
            accent: scheme.primaryContainer,
            time: DateTime(2026, 12, 7, 9, 41, 27),
            themeFontFamily: fonts.clock,
          ),
        ),
        label('Layout'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final l in ClockLayout.values)
            ChoiceChip(label: Text(l.label), selected: clock.layout == l, onSelected: (_) => edit((c) => c.copyWith(layout: l))),
        ]),
        label('Font'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in ClockFont.values)
            ChoiceChip(
              label: Text(f.label),
              selected: clock.font == f,
              tooltip: f == ClockFont.theme && !hasThemeFont ? 'Add a clock font below first' : null,
              onSelected: f == ClockFont.theme && !hasThemeFont ? null : (_) => edit((c) => c.copyWith(font: f)),
            ),
        ]),
        label('Weight'),
        LabeledSlider(
          value: clock.weight.toDouble(),
          min: 100,
          max: 900,
          divisions: 8,
          format: (v) => '${v.round()}',
          onChanged: (v) => edit((c) => c.copyWith(weight: v.round()), drag: 'clock.weight'),
        ),
        label('Size'),
        LabeledSlider(
          value: clock.scale,
          min: StyleLimits.minClockScale,
          max: StyleLimits.maxClockScale,
          divisions: 16,
          format: (v) => '${(v * 100).round()}%',
          onChanged: (v) => edit((c) => c.copyWith(scale: (v * 20).round() / 20), drag: 'clock.scale'),
        ),
        label('Color'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Use the launcher\'s accent color'),
          value: clock.useAccent,
          onChanged: (v) => edit((c) => c.copyWith(useAccent: v)),
        ),
        if (!clock.useAccent)
          ColorSwatchPicker(
            value: clock.color,
            swatches: ClockStyle.swatches,
            onChanged: (v) => edit((c) => c.copyWith(color: v), drag: 'clock.color'),
          ),
        label('Alignment'),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SegmentedButton<ClockAlignment>(
            showSelectedIcon: false,
            segments: [for (final a in ClockAlignment.values) ButtonSegment(value: a, label: Text(a.label))],
            selected: {clock.alignment},
            onSelectionChanged: (v) => edit((c) => c.copyWith(alignment: v.first)),
          ),
        ),
        label('Time format'),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('Phone setting')),
              ButtonSegment(value: 12, label: Text('12-hour')),
              ButtonSegment(value: 24, label: Text('24-hour')),
            ],
            selected: {clock.use24h == null ? 0 : (clock.use24h! ? 24 : 12)},
            onSelectionChanged: (v) => edit((c) => c.copyWith(use24h: v.first == 0 ? null : v.first == 24)),
          ),
        ),
        label('Digit animation'),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SegmentedButton<ClockAnimation>(
            showSelectedIcon: false,
            segments: [for (final a in ClockAnimation.values) ButtonSegment(value: a, label: Text(a.label))],
            selected: {clock.animation},
            onSelectionChanged: (v) => edit((c) => c.copyWith(animation: v.first)),
          ),
        ),
        const SizedBox(height: Gap.s),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show date'),
          value: clock.showDate,
          onChanged: (v) => edit((c) => c.copyWith(showDate: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show seconds'),
          value: clock.showSeconds,
          onChanged: (v) => edit((c) => c.copyWith(showSeconds: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Text shadow'),
          subtitle: const Text('Keeps the clock readable on bright wallpapers'),
          value: clock.shadow,
          onChanged: (v) => edit((c) => c.copyWith(shadow: v)),
        ),
      ],
    );
  }
}

class _FontTile extends ConsumerWidget {
  const _FontTile({
    required this.title,
    required this.subtitle,
    required this.font,
    required this.family,
    required this.sample,
    required this.onPick,
    required this.onRemove,
  });

  final String title;
  final String subtitle;
  final ThemeAsset? font;
  final String? family;
  final String sample;
  final ValueChanged<ThemeAsset> onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final f = font;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                Text(
                  f == null ? subtitle : '${f.extension.toUpperCase()} · ${formatBytes(f.bytes.length)}',
                  style: text.bodySmall,
                ),
                if (f != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: Text(sample, style: TextStyle(fontFamily: family, fontSize: 28)),
                  ),
              ],
            ),
          ),
          if (f != null) IconButton(tooltip: 'Remove', onPressed: onRemove, icon: const Icon(Icons.delete_outline)),
          OutlinedButton(
            onPressed: () async {
              final picked = await ref.read(fileServiceProvider).pick(extensions: const ['ttf', 'otf'], title: title);
              if (picked.isEmpty) return;
              final asset = ThemeAsset.fromFile(picked.first.name, picked.first.bytes);
              if (asset != null && asset.isFont) onPick(asset);
            },
            child: Text(f == null ? 'Add…' : 'Replace…'),
          ),
        ],
      ),
    );
  }
}
