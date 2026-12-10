import 'package:flutter_test/flutter_test.dart';
import 'package:horizon_theme_studio/features/catalog/domain/entities/app_entry.dart';
import 'package:horizon_theme_studio/features/icons/domain/usecases/match_icon_files.dart';

void main() {
  const apps = [
    AppEntry(label: 'WhatsApp', packageName: 'com.whatsapp'),
    AppEntry(label: 'Chrome', packageName: 'com.android.chrome'),
    AppEntry(label: 'Google Photos', packageName: 'com.google.android.apps.photos'),
    AppEntry(label: 'Samsung Camera', packageName: 'com.sec.android.app.camera'),
    AppEntry(label: 'Camera', packageName: 'com.android.camera2'),
  ];
  const match = MatchIconFiles();

  IconMatch one(String name) => match([name], apps).single;

  test('package names', () {
    expect(one('com.whatsapp.png').key, 'com.whatsapp');
    expect(one('com_android_chrome.webp').key, 'com.android.chrome');
  });

  test('labels and last segments', () {
    expect(one('WhatsApp.png').kind, MatchKind.label);
    expect(one('google-photos.png').key, 'com.google.android.apps.photos');
    expect(one('chrome.png').key, 'com.android.chrome');
  });

  test('ambiguous names are not guessed', () {
    // "camera" is the last segment of one package and the label of another.
    final m = one('camera.png');
    expect(m.key, 'com.android.camera2', reason: 'a unique label match wins');
    expect(one('random.png').isMatched, isFalse);
  });

  test('unknown but valid packages become new keys', () {
    final m = one('com.example.notes.png');
    expect(m.kind, MatchKind.newPackage);
    expect(m.key, 'com.example.notes');
  });

  test('package/activity via double underscore', () {
    final m = one('com.example.app__com.example.app.Main.png');
    expect(m.key, 'com.example.app/com.example.app.Main');
  });
}
