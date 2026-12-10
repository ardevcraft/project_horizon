# Horizon Theme Studio

Design, edit and export `.hztheme` packs for **HorizonLauncher**, on macOS, Windows, Linux and Android.

- **Icons:** assign artwork to apps by package name. Drop a folder of images and they're matched to apps by file name. You can also import a standard Android icon pack APK (Nova/ADW/Apex `appfilter.xml`), or generate icons from a shape, gradient and glyph.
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


## About Horizon Launcher

[Horizon Launcher](https://github.com/AR-DevCraft/HorizonLauncher) is an Android launcher project focused on bringing a modern, customizable, and refined home screen experience to Android devices.

Inspired by the flexibility of Android AOSP and the visual language of modern mobile interfaces, Horizon Launcher aims to offer a clean and customizable launcher experience.

Horizon Theme Studio extends that customization by providing a dedicated desktop environment for theme creators.

---

## Why Horizon Theme Studio?

Creating Android launcher themes shouldn't require manually editing JSON files, organizing hundreds of icon assets, or running command-line scripts.

Horizon Theme Studio brings the essential theme creation workflow into one graphical interface.

Whether you're creating a personal icon theme or preparing a complete theme package for distribution, the application helps simplify the process.

## Features

### Theme Management
- Create new Horizon Launcher themes.
- Import existing `.hztheme` packages.
- Edit theme metadata and descriptions.
- Configure theme identifiers, authors, and versions.
- Save theme projects for future editing.

### Icon Management
- Map Android package names to custom icons.
- Support icon names and individual image file paths.
- Configure multiple icon directories.
- Include Horizon Launcher's built-in application icon fallback mapping.
- Manage custom application icon mappings.

### Appearance Customization
- Configure application icon shapes.
- Adjust icon sizes.
- Customize application labels.
- Configure dock backgrounds.
- Enable or disable home screen and app drawer blur.
- Adjust blur radius and drawer opacity.
- Configure themed icon behavior.

### Clock Customization
- Multiple clock layouts.
- Clock font selection.
- Custom clock font support.
- Font weight and scaling.
- Clock alignment.
- Clock color customization.
- Clock animations.
- Date and seconds visibility.
- Clock shadow and accent settings.

### Asset Management
- Custom icon directories.
- Custom clock fonts.
- Wallpaper assets.
- Additional files and license documentation.

### Theme Export
- Build `.hztheme` packages.
- Use the bundled Horizon theme-building engine.
- Validate theme packages against the builder's supported format.
- Export themes ready for importing into Horizon Launcher.

---

## Supported Platforms

| Platform | Support |
|---|---|
| macOS | Desktop application target |
| Windows | Desktop application target |
| Linux | Potential future support |


---

## Creating Your First Theme

1. Open Horizon Theme Studio.
2. Create a new theme project.
3. Configure the theme name, author, version, and description.
4. Add your icon directories.
5. Map Android application package names to icon assets.
6. Customize launcher appearance and clock settings.
7. Add optional fonts, wallpaper, and license files.
8. Save your project.
9. Select **Build .hztheme** to export your theme.

Your exported theme can then be imported into a compatible Horizon Launcher installation.

---

## Theme Package

Horizon Launcher uses the `.hztheme` package extension for its theme distribution format.

A typical package contains:

```text
MyTheme.hztheme
│
├── theme.json
├── icons/
│   ├── whatsapp.png
│   ├── telegram.png
│   ├── chrome.png
│   └── ...
├── fonts/
│   └── Clock.ttf
├── wallpaper.jpg
├── LICENSE
└── README.txt
```

The actual contents depend on the assets included in the theme.

---

## License

The license for Horizon Theme Studio should be specified by the repository maintainers.

Theme assets and third-party icon collections may have their own licenses. Always preserve the original attribution and licensing requirements when redistributing theme packages.

---

## Part of the Horizon Ecosystem

Horizon Theme Studio is developed as part of the Horizon Launcher ecosystem.

**Horizon Launcher — Customize your Android experience.**

**Horizon Theme Studio — Create your own experience.**

- Android Launcher: [Horizon Launcher](https://github.com/AR-DevCraft/HorizonLauncher)
- Desktop Theme Editor: Horizon Theme Studio

---

*Made for the Horizon Launcher community.*
