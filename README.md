# Horizon Theme Studio

<p align="center">
  <img src="assets/launcher.png" alt="Horizon Theme Studio banner" width="100%" />
</p>

<p align="center">
  <strong>A dedicated workspace for creating beautiful Android launcher themes.</strong>
  <br />
  Create, customize, preview, validate, and export <code>.hztheme</code> packages with ease.
</p>

<p align="center">
  <a href="https://github.com/ardevcraft">
    <img src="https://img.shields.io/badge/GitHub-AR--DevCraft-181717?style=for-the-badge&logo=github" alt="GitHub" />
  </a>
  <img src="https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux%20%7C%20Android-blue?style=for-the-badge" alt="Platforms" />
  <img src="https://img.shields.io/badge/Flutter-Powered-02569B?style=for-the-badge&logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Status-Open%20Source-success?style=for-the-badge" alt="Open Source" />
</p>

---

## Overview

Creating Android launcher themes shouldn't require manually editing JSON files, organizing hundreds of icon assets, or running command-line scripts.

**Horizon Theme Studio** brings the entire theme creation workflow into a graphical application. It provides theme creators with tools to manage icons, customize launcher appearance, configure clocks, organize assets, preview their work, and export ready-to-use `.hztheme` packages.

Whether you're building a personal icon theme or preparing a complete theme package for distribution, Horizon Theme Studio makes the process more accessible.

## Screenshots

<p align="center">
  <img src="assets/studio_1.png" alt="Horizon Theme Studio - Theme editor interface" width="100%" />
  <br />
  <em>Theme editor — manage and customize your theme.</em>
</p>

<p align="center">
  <img src="assets/studio_2.png" alt="Horizon Theme Studio - Theme customization interface" width="100%" />
  <br />
  <em>Customization workspace — configure your launcher experience.</em>
</p>

---

## Features

### 🎨 Theme Management
- Create new Horizon Launcher themes.
- Import existing `.hztheme` packages.
- Edit theme metadata, author, and description.
- Save projects and continue editing later.
- Validate themes before exporting.

### 🧩 Advanced Icon Management
- Map Android application package names to custom icons.
- Import folders containing icon artwork.
- Automatically match images using filenames.
- Import compatible Android icon pack APKs using Nova/ADW/Apex `appfilter.xml`.
- Generate icons using shapes, gradients, and glyphs.
- Browse a built-in catalog of approximately 230 popular and system applications.
- Discover installed applications on supported Android devices.
- Review unmatched icon files and assign them manually.

### 🖌️ Launcher Appearance
- Configure application icon shapes.
- Adjust icon sizes.
- Customize application labels.
- Configure dock backgrounds.
- Enable or disable home screen and app drawer blur.
- Adjust drawer opacity and blur radius.
- Configure themed icon behavior.
- Support light and dark appearance settings.
- Leave individual settings unset to preserve the launcher's existing user preferences.

### 🕒 Clock Customization
- Multiple clock layouts.
- Clock font selection and custom font support.
- Font weight and scaling.
- Clock alignment and color.
- Clock animations.
- Date and seconds visibility.
- Clock shadow and accent settings.
- Support for custom TTF and OTF fonts.

### 🖼️ Asset Management
- Multiple wallpaper assets.
- Automatically generated wallpaper thumbnails.
- Gallery previews captured from the live phone preview.
- Custom icon directories.
- Additional theme files and license documentation.

### 👀 Live Preview & Editing
- Preview the home screen and application drawer.
- Undo and redo editing operations.
- Validate themes against Horizon Launcher's import rules.
- Review theme assets before export.

### 📦 Theme Export
- Build distributable `.hztheme` packages.
- Use the bundled theme-building engine.
- Validate package structure and supported fields.
- Export themes ready for compatible Horizon Launcher installations.

---

## Supported Platforms

| Platform | Availability |
|---|---|
| macOS | Desktop |
| Windows | Desktop |
| Linux | Desktop |
| Android | Supported device workflow |

The application is built with Flutter and uses platform-specific integrations where required.

---

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK compatible with the project's Flutter version
- Git
- Platform-specific development tools

### Clone the repository

```bash
git clone https://github.com/ardevcraft/HorizonThemeStudio.git

cd HorizonThemeStudio/horizon_theme_studio
```

### Generate platform files

The repository includes the Dart application code and customized platform files. Generate any missing platform scaffolding with:

```bash
flutter create \
  --org com.horizon \
  --project-name horizon_theme_studio \
  --platforms=android,macos,windows,linux .
```

This adds missing platform files while retaining existing customized files.

### Install dependencies

```bash
flutter pub get
```

### Run the application

```bash
# macOS
flutter run -d macos

# Windows
flutter run -d windows

# Linux
flutter run -d linux

# Android device
flutter run -d android
```

### Verify the project

```bash
flutter analyze
flutter test
```

**Linux note:** File dialogs require `zenity` or `kdialog`.

---

## Platform Integrations

Some platform files contain custom functionality and should be preserved when regenerating platform scaffolding.

| File | Purpose |
|---|---|
| `android/app/src/main/AndroidManifest.xml` | Package visibility queries for launchable applications |
| `android/app/src/main/kotlin/com/horizon/horizon_theme_studio/MainActivity.kt` | `installed_apps` platform channel for installed app labels, packages, and icons |
| `macos/Runner/DebugProfile.entitlements` | User-selected file access |
| `macos/Runner/Release.entitlements` | User-selected file access |

---

## Keyboard Shortcuts

| Action | macOS | Windows / Linux |
|---|---|---|
| New | `⌘ + N` | `Ctrl + N` |
| Open | `⌘ + O` | `Ctrl + O` |
| Save | `⌘ + S` | `Ctrl + S` |
| Undo | `⌘ + Z` | `Ctrl + Z` |
| Redo | `⇧ + ⌘ + Z` | `Ctrl + Y` |

---

## Icon Folder Import

Horizon Theme Studio supports automatic icon matching using image filenames.

| Filename | Matching behavior |
|---|---|
| `com.whatsapp.png` | Matches package `com.whatsapp` |
| `com_whatsapp.png` | Matches package `com.whatsapp` |
| `com.example.app__com.example.app.Main.png` | Matches package/activity |
| `WhatsApp.png` | Matches an application label when unambiguous |
| `whats-app.png` | Matches an application label when unambiguous |
| `whatsapp.png` | Matches a package ending in `.whatsapp` when unambiguous |

Unmatched files are presented in a review dialog so you can assign them manually.

**Android limitation:** Folder-based image import is unavailable on Android due to scoped storage restrictions. Select multiple images instead.

---

## Project Architecture

Horizon Theme Studio follows a feature-first architecture with Domain, Data, and Presentation layers, using Riverpod 3 for state management.

```text
lib/
├── core/
│   ├── files/
│   ├── images/
│   ├── platform/
│   ├── theme/
│   └── widgets/
│
├── features/
│   ├── catalog/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── icons/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── theme/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
├── app.dart
└── main.dart
```

### Main components

- **Core:** Shared file services, image utilities, platform information, theme system, and reusable widgets.
- **Catalog:** Built-in application catalog and installed application discovery.
- **Icons:** Icon management, filename matching, icon pack APK reading, and icon generation.
- **Theme:** Theme package handling, validation, document state, editing, and live preview.

---

## The `.hztheme` Format

Horizon Launcher uses the `.hztheme` extension for distributing theme packages.

A typical theme package looks like this:

```text
MyTheme.hztheme
│
├── theme.json
├── icons/
│   ├── whatsapp.png
│   ├── telegram.png
│   ├── chrome.png
│   └── ...
│
├── fonts/
│   └── Clock.ttf
│
├── wallpaper.jpg
├── LICENSE
└── README.txt
```

The actual package contents depend on the assets included in the theme.

The theme writer follows the launcher's expected manifest and import conventions. It also handles ZIP compatibility, optional style fields, and package validation.

Current launcher import limits:

| Limit | Maximum |
|---|---:|
| Icons | 3,000 |
| Wallpapers | 24 |
| Individual file size | 12 MB |
| Total package size | 96 MB |

---

## Known Limitations

- Icon pack entries using vector or adaptive XML drawables cannot be imported as regular pictures. Unsupported entries are skipped and counted.
- Android does not provide folder-based image importing in this workflow; select multiple images instead.
- Some platform features depend on operating-system permissions and integrations.

---

## About Horizon Launcher

<p align="center">
  <img src="assets/HorizonLauncher-icon.png" alt="Horizon Launcher icon" width="112" />
</p>

**Horizon Launcher** is an Android launcher project focused on delivering a modern, customizable, and refined home screen experience.

Inspired by Android AOSP and modern mobile interface design, it aims to bring flexibility and personalization to Android devices.

Horizon Theme Studio is a companion tool that gives theme creators a dedicated environment to build and customize themes for compatible Horizon Launcher versions.

**Important:** Horizon Launcher is a separate proprietary project. Its source code is not included in this repository and is not part of the Horizon Theme Studio open-source release.

---

## Part of the Horizon Ecosystem

| Project | Purpose |
|---|---|
| Horizon Launcher | Android home screen and launcher experience |
| Horizon Theme Studio | Open-source theme creation and editing toolkit |

**Horizon Launcher — Customize your Android experience.**

**Horizon Theme Studio — Create your own experience.**

Explore more projects from **AR-DevCraft**:

[GitHub Profile](https://github.com/ardevcraft)

---

## Contributing

Contributions, bug reports, feature suggestions, and improvements are welcome!

If you'd like to contribute:

1. Fork the repository.
2. Create a feature branch.
3. Make your changes.
4. Run `flutter analyze` and `flutter test`.
5. Submit a pull request with a clear description.

For bugs and feature requests, please open an issue in the repository.

---

## License

The license for Horizon Theme Studio should be defined in the repository's `LICENSE` file.

Third-party icon packs, wallpapers, fonts, and other theme assets may have their own licensing requirements. Preserve the original attribution and licensing conditions when redistributing them.

---

<p align="center">
  <strong>Made for theme creators and the Horizon Launcher community.</strong>
  <br />
  <a href="https://github.com/ardevcraft">AR-DevCraft</a>
</p>
