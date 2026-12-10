import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/validation_issue.dart';

enum StudioSection {
  details('Details', Icons.info_outline, Icons.info),
  icons('Icons', Icons.apps_outlined, Icons.apps),
  style('Style', Icons.tune_outlined, Icons.tune),
  clock('Clock & fonts', Icons.schedule_outlined, Icons.schedule),
  wallpapers('Wallpapers', Icons.wallpaper_outlined, Icons.wallpaper),
  export('Check & export', Icons.task_alt_outlined, Icons.task_alt);

  const StudioSection(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  static StudioSection forIssue(IssueSection s) => switch (s) {
        IssueSection.details => details,
        IssueSection.icons => icons,
        IssueSection.style => style,
        IssueSection.fonts => clock,
        IssueSection.wallpapers => wallpapers,
      };
}

class StudioSectionNotifier extends Notifier<StudioSection> {
  @override
  StudioSection build() => StudioSection.details;

  void show(StudioSection section) => state = section;
}

final studioSectionProvider =
    NotifierProvider<StudioSectionNotifier, StudioSection>(StudioSectionNotifier.new);
