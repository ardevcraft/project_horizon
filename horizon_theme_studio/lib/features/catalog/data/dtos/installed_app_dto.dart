import 'dart:typed_data';

import '../../domain/entities/app_entry.dart';

/// One launchable app as sent by the Android side of the `installed_apps`
/// channel: `{label, package, activity, icon}`.
class InstalledAppDto {
  const InstalledAppDto({
    required this.label,
    required this.packageName,
    required this.activity,
    this.icon,
  });

  final String label;
  final String packageName;
  final String activity;
  final Uint8List? icon;

  static InstalledAppDto? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final label = raw['label'];
    final pkg = raw['package'];
    final activity = raw['activity'];
    final icon = raw['icon'];
    if (label is! String || pkg is! String || activity is! String) return null;
    return InstalledAppDto(
      label: label,
      packageName: pkg,
      activity: activity,
      icon: icon is Uint8List ? icon : null,
    );
  }

  /// Icons target the whole package by default; the activity is kept so the
  /// user can switch to a per-activity key when an app has several launchers.
  AppEntry toDomain() => AppEntry(
        label: label,
        packageName: packageName,
        icon: icon,
        source: AppSource.installed,
      );
}
