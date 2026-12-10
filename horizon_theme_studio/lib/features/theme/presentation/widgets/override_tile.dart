import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// A setting the theme may or may not override. Off means "leave the user's
/// own setting"; on shows [control] for the value the theme applies.
class OverrideTile extends StatelessWidget {
  const OverrideTile({
    super.key,
    required this.title,
    required this.isSet,
    required this.onSetChanged,
    required this.control,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool isSet;
  final ValueChanged<bool> onSetChanged;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          title: Text(title),
          subtitle: Text(
            isSet ? (subtitle ?? 'Set by this theme') : 'Not set: keeps the user\'s setting',
            style: TextStyle(color: isSet ? null : scheme.onSurfaceVariant),
          ),
          value: isSet,
          onChanged: onSetChanged,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          child: isSet
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.m),
                  child: control,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// On/Off choice for boolean settings.
class OnOffSelector extends StatelessWidget {
  const OnOffSelector({super.key, required this.value, required this.onChanged, this.onLabel = 'On', this.offLabel = 'Off'});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String onLabel;
  final String offLabel;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: true, label: Text(onLabel)),
          ButtonSegment(value: false, label: Text(offLabel)),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}

/// Slider with its value shown alongside.
class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.format,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double value) format;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            label: format(value),
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 56, child: Text(format(value), textAlign: TextAlign.end)),
      ],
    );
  }
}
