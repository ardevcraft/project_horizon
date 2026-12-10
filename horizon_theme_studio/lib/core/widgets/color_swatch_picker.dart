import 'package:material_ui/material_ui.dart';

/// Swatches plus a hex field. Colors are ARGB ints.
class ColorSwatchPicker extends StatefulWidget {
  const ColorSwatchPicker({super.key, required this.value, required this.onChanged, this.swatches = defaultSwatches});

  final int value;
  final ValueChanged<int> onChanged;
  final List<int> swatches;

  static const defaultSwatches = [
    0xFFFFFFFF, 0xFFF2F2F7, 0xFF8E8E93, 0xFF1C1C1E, 0xFF000000, //
    0xFFFF3B30, 0xFFFF9500, 0xFFFFCC00, 0xFF34C759, 0xFF00C7BE,
    0xFF1AA6C1, 0xFF007AFF, 0xFF5856D6, 0xFFAF52DE, 0xFFFF2D55,
    0xFFA2845E, 0xFF0B3D2E, 0xFF14213D, 0xFF3A0CA3, 0xFF7B2CBF,
  ];

  @override
  State<ColorSwatchPicker> createState() => _ColorSwatchPickerState();
}

class _ColorSwatchPickerState extends State<ColorSwatchPicker> {
  late final TextEditingController _hex = TextEditingController(text: _toHex(widget.value));

  static String _toHex(int argb) => argb.toRadixString(16).padLeft(8, '0').toUpperCase();

  @override
  void didUpdateWidget(ColorSwatchPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hex = _toHex(widget.value);
    if (_parse(_hex.text) != widget.value) _hex.text = hex;
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  /// Accepts `RRGGBB` or `AARRGGBB`, with or without `#`.
  static int? _parse(String text) {
    final t = text.trim().replaceFirst('#', '');
    if (!RegExp(r'^([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(t)) return null;
    final v = int.parse(t, radix: 16);
    return t.length == 6 ? 0xFF000000 | v : v;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in widget.swatches)
              Semantics(
                button: true,
                selected: c == widget.value,
                label: '#${_toHex(c)}',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => widget.onChanged(c),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c == widget.value ? scheme.primary : scheme.outlineVariant,
                        width: c == widget.value ? 3 : 1,
                      ),
                    ),
                    child: c == widget.value
                        ? Icon(Icons.check, size: 16, color: Color(c).computeLuminance() > 0.5 ? Colors.black : Colors.white)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 180,
          child: TextField(
            controller: _hex,
            decoration: InputDecoration(
              labelText: 'Hex',
              prefixText: '#',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(10),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Color(widget.value), borderRadius: BorderRadius.circular(4)),
                  child: const SizedBox.square(dimension: 16),
                ),
              ),
            ),
            onChanged: (t) {
              final v = _parse(t);
              if (v != null) widget.onChanged(v);
            },
          ),
        ),
      ],
    );
  }
}
