import '../../../../core/files/file_service.dart';
import '../../../../core/images/image_tools.dart';
import '../../domain/entities/theme_project.dart';
import '../providers/studio_document_notifier.dart';

/// Turns picked or dropped images into wallpapers, each with a small
/// thumbnail for the launcher's picker. Returns how many were added.
Future<int> addWallpaperFiles(StudioDocumentNotifier doc, List<PickedFile> files) async {
  final items = <ThemeWallpaperItem>[];
  for (final f in files) {
    final asset = ThemeAsset.fromFile(f.name, f.bytes);
    if (asset == null || !asset.isImage) continue;
    if (await ImageTools.sizeOf(f.bytes) == null) continue;
    final thumb = await ImageTools.fitPng(f.bytes, maxWidth: 360, maxHeight: 800);
    final dot = f.name.lastIndexOf('.');
    items.add(ThemeWallpaperItem(
      name: _titleCase(dot > 0 ? f.name.substring(0, dot) : f.name),
      image: asset,
      thumb: thumb == null ? null : ThemeAsset(bytes: thumb, extension: 'png'),
    ));
  }
  doc.addWallpapers(items);
  return items.length;
}

String _titleCase(String stem) {
  final words = stem.replaceAll(RegExp(r'[_\-]+'), ' ').trim().split(RegExp(r'\s+'));
  final title = words.where((w) => w.isNotEmpty).map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
  return title.length > 40 ? title.substring(0, 40) : title;
}
