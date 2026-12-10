import 'dart:typed_data';

enum AppSource { catalog, installed, custom }

/// An app an icon can be assigned to.
class AppEntry {
  const AppEntry({
    required this.label,
    required this.packageName,
    this.activity,
    this.icon,
    this.source = AppSource.catalog,
  });

  final String label;
  final String packageName;

  /// Launcher activity class. When set, the icon targets only this activity.
  final String? activity;

  /// The app's current icon (installed apps only), as PNG.
  final Uint8List? icon;
  final AppSource source;

  /// The key used in `theme.json`: `package` or `package/activity`.
  String get key => activity == null ? packageName : '$packageName/$activity';
}
