import '../../../catalog/domain/entities/app_entry.dart';
import '../../../theme/domain/usecases/validate_theme.dart';

enum MatchKind { exactKey, packageName, label, lastSegment, newPackage, none }

class IconMatch {
  const IconMatch({required this.fileName, required this.kind, this.key, this.label});

  final String fileName;
  final MatchKind kind;

  /// Icon key the file was matched to, or `null` if nothing fit.
  final String? key;
  final String? label;

  bool get isMatched => key != null;

  IconMatch withTarget(String? key, String? label) =>
      IconMatch(fileName: fileName, kind: key == null ? MatchKind.none : kind, key: key, label: label);
}

/// Guesses which app each icon file belongs to from its name:
///
/// * `com.whatsapp.png`, `com_whatsapp.png` → the package itself
/// * `com.example.app__MainActivity.png` → `package/activity`
/// * `WhatsApp.png`, `whats-app.png` → an app whose label matches
/// * `whatsapp.png` → an app whose package ends in `.whatsapp`
///
/// Label and last-segment matches only count when exactly one app fits.
class MatchIconFiles {
  const MatchIconFiles();

  List<IconMatch> call(Iterable<String> fileNames, List<AppEntry> apps) {
    final byKey = <String, AppEntry>{for (final a in apps) a.key.toLowerCase(): a};
    final byLabel = <String, List<AppEntry>>{};
    final bySegment = <String, List<AppEntry>>{};
    for (final a in apps) {
      byLabel.putIfAbsent(_compact(a.label), () => []).add(a);
      bySegment.putIfAbsent(_compact(a.packageName.split('.').last), () => []).add(a);
    }

    return [
      for (final name in fileNames) _match(name, byKey, byLabel, bySegment),
    ];
  }

  IconMatch _match(
    String fileName,
    Map<String, AppEntry> byKey,
    Map<String, List<AppEntry>> byLabel,
    Map<String, List<AppEntry>> bySegment,
  ) {
    final base = fileName.split(RegExp(r'[/\\]')).last;
    final dot = base.lastIndexOf('.');
    final stem = (dot > 0 ? base.substring(0, dot) : base).trim();

    IconMatch hit(MatchKind kind, String key, String label) =>
        IconMatch(fileName: fileName, kind: kind, key: key, label: label);

    // package/activity written with "__" since "/" can't be in a file name.
    // Order matters: the package/activity reading must win over treating
    // "app__Main" as one long package segment.
    final candidates = {
      if (stem.contains('__')) stem.replaceAll('__', '/'),
      stem,
      stem.replaceAll('_', '.'),
    };
    for (final c in candidates) {
      final known = byKey[c.toLowerCase()];
      if (known != null) {
        return hit(c.contains('/') ? MatchKind.exactKey : MatchKind.packageName, known.key, known.label);
      }
    }

    final unique = byLabel[_compact(stem)];
    if (unique != null && unique.length == 1) {
      return hit(MatchKind.label, unique.single.key, unique.single.label);
    }
    final segment = bySegment[_compact(stem)];
    if (segment != null && segment.length == 1) {
      return hit(MatchKind.lastSegment, segment.single.key, segment.single.label);
    }

    for (final c in candidates) {
      if (c.contains('.') && isValidIconKey(c)) {
        return hit(MatchKind.newPackage, c, c.split('/').first.split('.').last);
      }
    }
    return IconMatch(fileName: fileName, kind: MatchKind.none);
  }

  static String _compact(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
}
