import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'page_header.dart';

/// A titled card that groups related settings.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, this.subtitle, this.trailing, required this.children});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Gap.xl, Gap.xs, Gap.lg, Gap.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(subtitle!, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Scrollable page with a header and a readable max width.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.maxWidth = 820,
  });

  final String? title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    Widget constrained(Widget child) => Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth + Gap.xxxl * 2), child: child),
        );
    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xxxl),
      children: [
        if (title != null) constrained(PageHeader(title: title!, subtitle: subtitle, trailing: actions)),
        constrained(
          Padding(
            padding: EdgeInsets.fromLTRB(Gap.xxxl, title == null ? Gap.xxxl : 0, Gap.xxxl, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, c) in children.indexed) ...[
                  if (i > 0) const SizedBox(height: Gap.xl),
                  c,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
