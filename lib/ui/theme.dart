import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// Thème de l'application : formes arrondies, polices rondes, palette verte et terracotta.
ThemeData appTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Palette.forest).copyWith(
    primary: Palette.forest,
    onPrimary: Colors.white,
    primaryContainer: Palette.mintPale,
    onPrimaryContainer: Palette.forest,
    secondary: Palette.terracotta,
    onSecondary: Colors.white,
    secondaryContainer: Palette.sandPale,
    onSecondaryContainer: const Color(0xFF6B3E17),
    surface: Palette.cream,
    onSurface: Palette.ink,
    onSurfaceVariant: Palette.muted,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Palette.cream,
    outline: const Color(0xFFCBD5CF),
    outlineVariant: const Color(0xFFE3E8E4),
  );

  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Nunito',
  );
  final text = base.textTheme;
  const stadium = StadiumBorder();

  return base.copyWith(
    scaffoldBackgroundColor: Palette.cream,
    textTheme: text.copyWith(
      displayLarge: display(64, weight: FontWeight.w700),
      displayMedium: display(48, weight: FontWeight.w700),
      displaySmall: display(36),
      headlineMedium: display(28),
      headlineSmall: display(24),
      titleLarge: display(22),
      titleMedium: text.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: Palette.ink,
      ),
      titleSmall: text.titleSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: Palette.forest,
      ),
      bodyMedium: text.bodyMedium?.copyWith(color: Palette.ink),
      bodySmall: text.bodySmall?.copyWith(
        color: Palette.muted,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Palette.forest,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: display(24),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: ChipThemeData(
      shape: stadium,
      side: BorderSide.none,
      backgroundColor: Palette.mintPale,
      selectedColor: Palette.mint,
      checkmarkColor: Palette.forest,
      labelStyle: const TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700,
        color: Palette.forest,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: stadium,
        minimumSize: const Size(64, 54),
        textStyle: display(18),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: stadium,
        minimumSize: const Size(64, 50),
        backgroundColor: Colors.white,
        side: const BorderSide(color: Palette.mintPale, width: 2),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: stadium,
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: stadium,
        minimumSize: const Size(0, 50),
        backgroundColor: Colors.white,
        selectedBackgroundColor: Palette.mint,
        selectedForegroundColor: Palette.forest,
        side: const BorderSide(color: Palette.mintPale, width: 2),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Palette.mintPale, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Palette.pine, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      titleTextStyle: display(24),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Palette.forest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      contentTextStyle: const TextStyle(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
    ),
  );
}
