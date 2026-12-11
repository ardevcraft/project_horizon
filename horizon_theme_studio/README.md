# Horizon Theme Studio

Design, edit and export `.hztheme` packs for **HorizonLauncher**, on macOS, Windows, Linux and Android.

- **Icons:** assign artwork to apps by package name. PNG, WebP, JPEG and **SVG** are accepted; SVG is rendered to a 256 px PNG, because the launcher reads bitmaps. On desktop, **drop an image onto a tile** to set that app's icon, or drop several files or a folder anywhere and they're matched to apps by file name. You can also import a standard Android icon pack APK (Nova/ADW/Apex `appfilter.xml`), or generate icons from a shape, gradient and glyph.
- **Add a package icon:** give any package an icon, including apps that aren't in any list. You can paste a Play Store link and the package name is taken from it.
- **App lists:** a built-in catalog of ~230 popular and system apps, the apps installed on the device (Android), keys from any opened theme, or a package you type yourself.
- **Style:** icon shape and size, labels, dock, drawer opacity, blur and light/dark. Each setting can be left unset so the user's own choice is kept.
- **Clock & fonts:** layout, font, weight, size, color, alignment, time format and animation, plus TTF/OTF clock and label fonts.
- **Wallpapers:** multiple wallpapers with auto-generated thumbnails, plus a gallery preview captured from the live phone preview.
- **Live preview** of the home screen and app drawer, **undo/redo**, and validation against the launcher's real import rules before export.

## Setup

The repository holds the Dart code and a few platform files. Generate the rest of the platform folders once:

```bash
cd horizon_theme_studio
flutter create --org com.horizon --project-name horizon_theme_studio --platforms=android,macos,windows,linux .
flutter pub get
flutter analyze
flutter test
```

`flutter create .` only adds missing files. It keeps the customised ones:

| File | Why it's customised |
| --- | --- |
| `android/app/src/main/AndroidManifest.xml` | `<queries>` for launchable apps, so the studio can list installed apps without `QUERY_ALL_PACKAGES` |
| `android/app/src/main/kotlin/com/horizon/horizon_theme_studio/MainActivity.kt` | `installed_apps` method channel (labels, packages, icons) |
| `macos/Runner/DebugProfile.entitlements`, `Release.entitlements` | user-selected file read/write for open/save dialogs and drag and drop |

Run it:

```bash
flutter run -d macos     # or windows, linux, or an Android device
```

Linux needs `zenity` (or `kdialog`) for file dialogs.

## Design system

`lib/core/theme/app_theme.dart` is the Horizon Launcher design system (colors, `Gap`, `AppRadius`, `AppSize`). It differs from the supplied version in two ways:
- `package:flutter/material.dart` replaces the `material_ui` import.
- `onSurfaceVariant` and `hintColor` are set to the muted text color, because Material widgets read secondary text from those slots and `outline` is the border color.

The theme asks for the **Inter** font. To use it rather than the system font, add the font files under `assets/fonts/` and declare them in `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
```

## Keyboard shortcuts (desktop)

| | macOS | Windows / Linux |
| --- | --- | --- |
| New / Open / Save | ⌘N / ⌘O / ⌘S | Ctrl+N / Ctrl+O / Ctrl+S |
| Undo / Redo | ⌘Z / ⇧⌘Z | Ctrl+Z / Ctrl+Y |

## Icon file names for folder import

| File name | Becomes |
| --- | --- |
| `com.whatsapp.png`, `com_whatsapp.png` | `com.whatsapp` |
| `com.example.app__com.example.app.Main.png` | `com.example.app/com.example.app.Main` |
| `WhatsApp.png`, `whats-app.png` | the app whose label matches (if only one does) |
| `whatsapp.png` | the app whose package ends in `.whatsapp` (if only one does) |

SVG folders (for example candy-icons or Reversal sources) work the same way.

Unmatched files are listed in the review dialog so you can pick the app.

## Structure

Feature-first, with domain / data / presentation layers and Riverpod 3:

```
lib/
├── core/            files, images, theme, shared widgets
└── features/
    ├── theme/       .hztheme format, validation, document state, editor screens, preview
    ├── catalog/     built-in app catalog + installed apps channel
    └── icons/       icon grid, filename matching, icon pack APK reader, generator
```

The `.hztheme` writer follows `HorizonThemeManifest.kt` / `ThemeRepository.kt` from the launcher. It writes enum names the way kotlinx.serialization expects, leaves out unset style fields, deflates every zip entry (the launcher's `ZipInputStream` can't read stored entries that use data descriptors), and keeps within the launcher's limits: 3,000 icons, 24 wallpapers, 12 MB per file, 96 MB per pack.

## Known limits

- Icon packs whose icons are vector or adaptive XML drawables can't be imported as pictures; those entries are skipped and counted.
- On Android, "folder of images" isn't offered (scoped storage); pick multiple images instead.
