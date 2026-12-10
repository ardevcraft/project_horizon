typedef Json = Map<String, Object?>;

String? asStringOrNull(Object? v) => v is String ? v : null;
String asString(Object? v, [String fallback = '']) => v is String ? v : fallback;
int? asIntOrNull(Object? v) => v is num ? v.toInt() : null;
double? asDoubleOrNull(Object? v) => v is num ? v.toDouble() : null;
bool? asBoolOrNull(Object? v) => v is bool ? v : null;
Json? asJsonOrNull(Object? v) =>
    v is Map ? v.map((k, value) => MapEntry(k.toString(), value)) : null;

/// `roundedSquare` → `ROUNDED_SQUARE`: how kotlinx.serialization writes the
/// launcher's Kotlin enums.
String enumWireName(Enum value) => value.name
    .replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]}')
    .toUpperCase();

/// Reverse of [enumWireName]; unknown names give `null` instead of failing.
T? enumFromWire<T extends Enum>(List<T> values, Object? wire) {
  if (wire is! String) return null;
  for (final v in values) {
    if (enumWireName(v) == wire) return v;
  }
  return null;
}
