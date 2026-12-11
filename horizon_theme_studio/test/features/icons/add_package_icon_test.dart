import 'package:flutter_test/flutter_test.dart';
import 'package:horizon_theme_studio/features/icons/presentation/widgets/add_package_icon_dialog.dart';

void main() {
  test('Play Store links become package names', () {
    expect(
      normalizePackageInput('https://play.google.com/store/apps/details?id=com.whatsapp&hl=en'),
      'com.whatsapp',
    );
    expect(normalizePackageInput('  com.example.app  '), 'com.example.app');
    expect(normalizePackageInput('com.example.app/com.example.app.Main'), 'com.example.app/com.example.app.Main');
  });
}
