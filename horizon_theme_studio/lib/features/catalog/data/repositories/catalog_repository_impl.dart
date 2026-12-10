import '../../domain/entities/app_entry.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/builtin_catalog.dart';
import '../datasources/installed_apps_channel.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this.channel);

  final InstalledAppsChannel channel;

  @override
  List<AppEntry> builtIn() => [
        for (final (label, pkg) in builtinCatalog) AppEntry(label: label, packageName: pkg),
      ];

  @override
  bool get canListInstalled => channel.isSupported;

  @override
  Future<List<AppEntry>> installed() async {
    final apps = await channel.list();
    // One entry per package; the channel can return several launcher activities.
    final seen = <String>{};
    return [
      for (final a in apps)
        if (seen.add(a.packageName)) a.toDomain(),
    ]..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
  }
}
