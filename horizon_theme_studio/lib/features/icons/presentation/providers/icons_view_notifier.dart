import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/domain/entities/app_entry.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../theme/presentation/providers/studio_document_notifier.dart';

enum IconFilter {
  all('All'),
  themed('Has icon'),
  missing('Missing'),
  installed('Installed');

  const IconFilter(this.label);
  final String label;
}

class IconsViewState {
  const IconsViewState({this.query = '', this.filter = IconFilter.all, this.selected = const {}});

  final String query;
  final IconFilter filter;

  /// Selected icon keys, for batch actions.
  final Set<String> selected;

  IconsViewState copyWith({String? query, IconFilter? filter, Set<String>? selected}) => IconsViewState(
        query: query ?? this.query,
        filter: filter ?? this.filter,
        selected: selected ?? this.selected,
      );
}

class IconsViewNotifier extends Notifier<IconsViewState> {
  @override
  IconsViewState build() => const IconsViewState();

  void search(String query) => state = state.copyWith(query: query);
  void filterBy(IconFilter filter) => state = state.copyWith(filter: filter, selected: const {});

  void toggle(String key) {
    final next = {...state.selected};
    if (!next.remove(key)) next.add(key);
    state = state.copyWith(selected: next);
  }

  void selectAll(Iterable<String> keys) => state = state.copyWith(selected: keys.toSet());
  void clearSelection() => state = state.copyWith(selected: const {});
}

final iconsViewProvider = NotifierProvider<IconsViewNotifier, IconsViewState>(IconsViewNotifier.new);

/// Apps shown in the grid after search and filter, alphabetically.
final visibleAppsProvider = Provider<List<AppEntry>>((ref) {
  final apps = ref.watch(allAppsProvider);
  final icons = ref.watch(studioDocumentProvider.select((d) => d.project.icons));
  final view = ref.watch(iconsViewProvider.select((v) => (v.query, v.filter)));
  final q = view.$1.trim().toLowerCase();

  final list = apps.where((a) {
    final matchesFilter = switch (view.$2) {
      IconFilter.all => true,
      IconFilter.themed => icons.containsKey(a.key),
      IconFilter.missing => !icons.containsKey(a.key),
      IconFilter.installed => a.source == AppSource.installed,
    };
    if (!matchesFilter) return false;
    return q.isEmpty || a.label.toLowerCase().contains(q) || a.key.toLowerCase().contains(q);
  }).toList()
    ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
  return list;
});
