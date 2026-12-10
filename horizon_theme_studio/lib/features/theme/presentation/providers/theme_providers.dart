import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/hztheme_archive.dart';
import '../../data/repositories/theme_package_repository_impl.dart';
import '../../domain/entities/validation_issue.dart';
import '../../domain/repositories/theme_package_repository.dart';
import '../../domain/usecases/validate_theme.dart';
import 'studio_document_notifier.dart';

final themePackageRepositoryProvider = Provider<ThemePackageRepository>(
  (ref) => const ThemePackageRepositoryImpl(HzthemeArchive()),
);

/// Validation of the current project, recomputed on every edit.
final validationProvider = Provider<List<ValidationIssue>>((ref) {
  final project = ref.watch(studioDocumentProvider.select((d) => d.project));
  return const ValidateTheme()(project);
});
