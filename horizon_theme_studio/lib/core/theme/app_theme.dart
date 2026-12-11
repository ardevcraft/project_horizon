import 'package:flutter/material.dart';

/// Horizon Launcher — Design System
abstract final class AppColors {
  static const primary = Color(0xFF1AA6C1);
  static const primaryHover = Color(0xFF168DA5);

  // Light surfaces
  static const lightBackground = Color(0xFFF7F9FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceAlt = Color(0xFFF1F4F6);
  static const lightBorder = Color(0xFFE5EAED);

  // Dark surfaces
  static const darkBackground = Color(0xFF111518);
  static const darkSurface = Color(0xFF191F23);
  static const darkSurfaceAlt = Color(0xFF222A2F);
  static const darkBorder = Color(0xFF303A40);

  // Text
  static const lightText = Color(0xFF182126);
  static const lightMuted = Color(0xFF75818A);

  static const darkText = Color(0xFFE8EEF1);
  static const darkMuted = Color(0xFF94A1A9);

  // Semantic
  static const success = Color(0xFF269B70);
  static const warning = Color(0xFFD69B37);
  static const error = Color(0xFFE05252);
  static const info = Color(0xFF398BCB);
}

/// Compact spacing system.
abstract final class Gap {
  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const xxl = 20.0;
  static const xxxl = 24.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
}

/// Consistent corner radii.
abstract final class AppRadius {
  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 10.0;
  static const xl = 12.0;
}

/// Component dimensions.
abstract final class AppSize {
  static const buttonHeight = 36.0;
  static const inputHeight = 38.0;
  static const toolbarHeight = 48.0;
  static const sidebarWidth = 240.0;
  static const iconSize = 18.0;
}

/// Application theme.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    final surfaceAlt = isDark
        ? AppColors.darkSurfaceAlt
        : AppColors.lightSurfaceAlt;

    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final foreground = isDark ? AppColors.darkText : AppColors.lightText;

    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.primary,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: surface,
      onSurface: foreground,
      // Added: secondary text and icons (Material reads this slot).
      onSurfaceVariant: muted,
      outline: border,
      outlineVariant: border,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surfaceAlt,
      surfaceContainerHigh: surfaceAlt,
      surfaceContainerHighest: surfaceAlt,
      primaryContainer: AppColors.primary.withValues(alpha: 0.12),
      onPrimaryContainer: isDark
          ? const Color(0xFF8BE4F1)
          : const Color(0xFF087B91),
      secondaryContainer: surfaceAlt,
      onSecondaryContainer: foreground,
      errorContainer: AppColors.error.withValues(alpha: 0.12),
      onErrorContainer: AppColors.error,
      tertiary: AppColors.success,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.success.withValues(alpha: 0.12),
      onTertiaryContainer: AppColors.success,
      surfaceTint: Colors.transparent,
      inverseSurface: foreground,
      onInverseSurface: background,
      inversePrimary: AppColors.primary,
      scrim: Colors.black54,
    );

    final textTheme =
        Typography.material2021(
          platform: TargetPlatform.macOS,
          colorScheme: scheme,
        ).black.apply(
          bodyColor: foreground,
          displayColor: foreground,
          fontFamily: 'Inter',
        );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      useMaterial3: true,
      visualDensity: VisualDensity.compact,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: 'Inter',
      textTheme: textTheme,
      hintColor: muted,

      // Surfaces
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: border),
        ),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? surfaceAlt : background,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: 10,
        ),
        hintStyle: TextStyle(color: muted, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(0, AppSize.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSize.buttonHeight),
          foregroundColor: foreground,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(0, AppSize.buttonHeight),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),

      // Navigation and lists
      listTileTheme: ListTileThemeData(
        dense: true,
        minVerticalPadding: 4,
        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg),
        iconColor: muted,
        textColor: foreground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),

      // Selection
      checkboxTheme: CheckboxThemeData(
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
      ),

      switchTheme: SwitchThemeData(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),

      // Icons and tooltips
      iconTheme: IconThemeData(color: muted, size: AppSize.iconSize),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightText,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 11),
      ),

      // Dialogs
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: border),
        ),
      ),

      // Scrollbars
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(8),
        thumbVisibility: WidgetStateProperty.all(true),
      ),

      // Menus
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: border),
        ),
        textStyle: TextStyle(color: foreground, fontSize: 13),
      ),
    );
  }
}
