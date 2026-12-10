import 'dart:io';

import 'package:flutter/services.dart';

import '../dtos/installed_app_dto.dart';

/// Lists launchable apps through the `installed_apps` method channel
/// implemented in `android/app/src/main/kotlin/.../MainActivity.kt`.
class InstalledAppsChannel {
  const InstalledAppsChannel();

  static const _channel = MethodChannel('horizon_theme_studio/installed_apps');

  bool get isSupported => Platform.isAndroid;

  Future<List<InstalledAppDto>> list() async {
    if (!isSupported) return const [];
    final raw = await _channel.invokeListMethod<Object?>('list');
    return [
      for (final item in raw ?? const <Object?>[])
        if (InstalledAppDto.fromMap(item) case final InstalledAppDto app) app,
    ];
  }
}
