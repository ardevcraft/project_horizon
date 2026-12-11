import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Title row at the top of every editor page.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.trailing = const [], this.bottom});

  final String title;
  final String? subtitle;
  final List<Widget> trailing;

  /// Optional full-width widget under the title (e.g. a progress bar).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xxxl, Gap.xxl, Gap.xxxl, Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Gap.xl,
            runSpacing: Gap.lg,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 20)),
                  if (subtitle != null) ...[
                    const SizedBox(height: Gap.xs),
                    Text(subtitle!, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ],
              ),
              if (trailing.isNotEmpty)
                Wrap(spacing: Gap.md, runSpacing: Gap.md, children: trailing),
            ],
          ),
          if (bottom != null) ...[const SizedBox(height: Gap.lg), bottom!],
        ],
      ),
    );
  }
}
