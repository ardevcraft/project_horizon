import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/presentation/providers/studio_document_notifier.dart';
import '../../data/datasources/installed_apps_channel.dart';
import '../../data/repositories/catalog_repository_impl.dart';
import '../../domain/entities/app_entry.dart';
import '../../domain/repositories/catalog_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => const CatalogRepositoryImpl(InstalledAppsChannel()),
);

/// Apps installed on this device (empty off Android).
final installedAppsProvider = FutureProvider<List<AppEntry>>((ref) {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.canListInstalled ? repo.installed() : Future.value(const []);
});

/// Every app the icon editor knows about: installed apps first, then the
/// built-in catalog, then any key already in the theme that neither lists.
final allAppsProvider = Provider<List<AppEntry>>((ref) {
  final installed = ref.watch(installedAppsProvider).value ?? const <AppEntry>[];
  final builtIn = ref.watch(catalogRepositoryProvider).builtIn();
  final iconKeys = ref.watch(studioDocumentProvider.select((d) => d.project.icons)).keys;

  final byKey = <String, AppEntry>{};
  for (final app in [...installed, ...builtIn]) {
    byKey.putIfAbsent(app.key, () => app);
  }
  for (final key in iconKeys) {
    if (byKey.containsKey(key)) continue;
    final slash = key.indexOf('/');
    final pkg = slash < 0 ? key : key.substring(0, slash);
    final known = byKey[pkg];
    byKey[key] = AppEntry(
      label: known?.label ?? pkg.split('.').last,
      packageName: pkg,
      activity: slash < 0 ? null : key.substring(slash + 1),
      icon: known?.icon,
      source: AppSource.custom,
    );
  }
  return byKey.values.toList();
});
