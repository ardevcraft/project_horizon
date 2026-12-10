import '../entities/app_entry.dart';

abstract interface class CatalogRepository {
  /// Popular apps bundled with the studio.
  List<AppEntry> builtIn();

  /// Whether this device can list its installed apps (Android only).
  bool get canListInstalled;

  /// Launchable apps on this device, with their current icons.
  Future<List<AppEntry>> installed();
}
