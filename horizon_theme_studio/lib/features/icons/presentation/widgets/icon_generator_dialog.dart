import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/color_swatch_picker.dart';
import '../../../theme/domain/entities/style_config.dart';
import 'icon_renderer.dart';

/// Designs a generated icon style, previewed on [samples] (label, app icon).
/// Returns the chosen style, or `null` on cancel.
Future<GeneratedIconStyle?> showIconGenerator(
  BuildContext context, {
  required String title,
  required String actionLabel,
  required List<(String, Uint8List?)> samples,
  GeneratedIconStyle initial = const GeneratedIconStyle(),
}) {
  return showDialog<GeneratedIconStyle>(
    context: context,
    builder: (_) => _GeneratorDialog(title: title, actionLabel: actionLabel, samples: samples, initial: initial),
  );
}

class _GeneratorDialog extends StatefulWidget {
  const _GeneratorDialog({required this.title, required this.actionLabel, required this.samples, required this.initial});

  final String title;
  final String actionLabel;
  final List<(String, Uint8List?)> samples;
  final GeneratedIconStyle initial;

  @override
  State<_GeneratorDialog> createState() => _GeneratorDialogState();
}

class _GeneratorDialogState extends State<_GeneratorDialog> {
  late GeneratedIconStyle _style = widget.initial;
  bool _editingSecond = false;

  bool get _hasAppIcons => widget.samples.any((s) => s.$2 != null);

  void _set(GeneratedIconStyle s) => setState(() => _style = s);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final samples = widget.samples.take(4).toList();

    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Shape', style: text.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final shape in IconShape.values)
            ChoiceChip(
              label: Text(shape == IconShape.system ? 'Square' : shape.label),
              selected: _style.shape == shape,
              onSelected: (_) => _set(_style.copyWith(shape: shape)),
            ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Text('Background', style: text.labelLarge),
          const Spacer(),
          const Text('Gradient'),
          Switch(
            value: _style.background2 != null,
            onChanged: (v) {
              _editingSecond = v;
              _set(_style.copyWith(background2: () => v ? 0xFF5856D6 : null));
            },
          ),
        ]),
        if (_style.background2 != null)
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Start color')),
              ButtonSegment(value: true, label: Text('End color')),
            ],
            selected: {_editingSecond},
            onSelectionChanged: (s) => setState(() => _editingSecond = s.first),
          ),
        const SizedBox(height: 8),
        ColorSwatchPicker(
          value: _editingSecond && _style.background2 != null ? _style.background2! : _style.background,
          onChanged: (c) => _set(_editingSecond && _style.background2 != null
              ? _style.copyWith(background2: () => c)
              : _style.copyWith(background: c)),
        ),
        const SizedBox(height: 16),
        Text('Glyph', style: text.labelLarge),
        const SizedBox(height: 6),
        SegmentedButton<GlyphKind>(
          showSelectedIcon: false,
          segments: [
            for (final g in GlyphKind.values)
              if (g != GlyphKind.appIcon || _hasAppIcons) ButtonSegment(value: g, label: Text(g.label)),
          ],
          selected: {_style.glyph},
          onSelectionChanged: (s) => _set(_style.copyWith(glyph: s.first)),
        ),
        const SizedBox(height: 8),
        if (_style.glyph == GlyphKind.text)
          TextField(
            decoration: const InputDecoration(labelText: 'Text (1–3 characters work best)'),
            maxLength: 4,
            onChanged: (v) => _set(_style.copyWith(text: v)),
          ),
        if (_style.glyph == GlyphKind.symbol)
          Wrap(spacing: 4, runSpacing: 4, children: [
            for (final icon in generatorSymbols)
              IconButton.outlined(
                isSelected: _style.symbol == icon,
                onPressed: () => _set(_style.copyWith(symbol: icon)),
                icon: Icon(icon),
              ),
          ]),
        if (_style.glyph != GlyphKind.appIcon) ...[
          const SizedBox(height: 12),
          Text('Glyph color', style: text.labelLarge),
          const SizedBox(height: 6),
          ColorSwatchPicker(value: _style.foreground, onChanged: (c) => _set(_style.copyWith(foreground: c))),
        ],
        const SizedBox(height: 12),
        Text('Glyph size', style: text.labelLarge),
        Slider(
          value: _style.glyphScale,
          min: 0.5,
          max: 1.5,
          divisions: 20,
          label: '${(_style.glyphScale * 100).round()}%',
          onChanged: (v) => _set(_style.copyWith(glyphScale: v)),
        ),
      ],
    );

    final preview = Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: [
        for (final (label, icon) in samples)
          Column(mainAxisSize: MainAxisSize.min, children: [
            _LivePreview(style: _style, label: label, appIcon: icon),
            const SizedBox(height: 6),
            SizedBox(width: 88, child: Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
      ],
    );

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 640,
        height: 560,
        child: LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 560;
          return wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 220, child: Center(child: preview)),
                  const VerticalDivider(),
                  Expanded(child: SingleChildScrollView(child: controls)),
                ])
              : SingleChildScrollView(child: Column(children: [preview, const Divider(height: 32), controls]));
        }),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _style), child: Text(widget.actionLabel)),
      ],
    );
  }
}

/// Renders the real output (same code as the export) so the preview is exact.
class _LivePreview extends StatelessWidget {
  const _LivePreview({required this.style, required this.label, this.appIcon});

  final GeneratedIconStyle style;
  final String label;
  final Uint8List? appIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 88,
      child: FutureBuilder<Uint8List>(
        future: renderGeneratedIcon(style, label: label, appIcon: appIcon, size: 176),
        builder: (context, snap) => snap.hasData
            ? Image.memory(snap.data!, gaplessPlayback: true)
            : const Center(child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))),
      ),
    );
  }
}
