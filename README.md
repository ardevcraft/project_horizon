# Horizon Theme Studio

**A desktop theme creation toolkit for Horizon Launcher.**

Horizon Theme Studio is a cross-platform desktop application that makes creating and managing Horizon Launcher themes easier. Design your own launcher experience, map Android applications to custom icons, customize visual styles, manage theme assets, and package everything into a ready-to-import `.hztheme` file.

Available as a desktop development project for **macOS and Windows**.

---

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
