import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'palette.dart';

/// Rôle du compte connecté (`null` : personne). Choisit l'univers de couleurs de l'application.
final currentRole = ValueNotifier<Role?>(null);

/// Thème de l'application : formes arrondies, polices rondes, palette verte et terracotta.
///
/// [brightness] suit le réglage clair/sombre du téléphone.
/// [warmHero] : l'univers d'Aria (en-tête chaud, actions vertes).
ThemeData appTheme({
  Brightness brightness = Brightness.light,
  bool warmHero = false,
}) {
  final p = paletteFor(brightness, warmHero: warmHero);
  final dark = p.isDark;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: Brand.forest,
        brightness: brightness,
      ).copyWith(
        primary: p.forest,
        onPrimary: dark ? p.cream : Colors.white,
        primaryContainer: p.mintPale,
        onPrimaryContainer: p.forest,
        secondary: p.terracotta,
        onSecondary: Colors.white,
        secondaryContainer: p.sandPale,
        onSecondaryContainer: p.warmText,
        surface: p.cream,
        onSurface: p.ink,
        onSurfaceVariant: p.muted,
        surfaceContainerLowest: p.card,
        surfaceContainerLow: p.card,
        surfaceContainer: p.card,
        surfaceContainerHigh: p.cream,
        outline: dark ? const Color(0xFF3A4C46) : const Color(0xFFCBD5CF),
        outlineVariant: dark
            ? const Color(0xFF26352F)
            : const Color(0xFFE3E8E4),
      );

  final base = ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    useMaterial3: true,
    fontFamily: 'Nunito',
  );
  final text = base.textTheme;
  const stadium = StadiumBorder();
  const nunito = 'Nunito';

  return base.copyWith(
    scaffoldBackgroundColor: p.cream,
    extensions: [p],
    // Transitions douces entre les écrans : fondu et léger glissement.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
    textTheme: text.copyWith(
      displayLarge: display(64, color: p.forest, weight: FontWeight.w700),
      displayMedium: display(48, color: p.forest, weight: FontWeight.w700),
      displaySmall: display(36, color: p.forest),
      headlineMedium: display(28, color: p.forest),
      headlineSmall: display(24, color: p.forest),
      titleLarge: display(22, color: p.forest),
      titleMedium: text.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: p.ink,
      ),
      titleSmall: text.titleSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: p.forest,
      ),
      bodyMedium: text.bodyMedium?.copyWith(color: p.ink),
      bodySmall: text.bodySmall?.copyWith(
        color: p.muted,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.forest,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: display(24, color: p.forest),
    ),
    cardTheme: CardThemeData(
      color: p.card,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: ChipThemeData(
      shape: stadium,
      side: BorderSide.none,
      backgroundColor: p.mintPale,
      selectedColor: p.mint,
      checkmarkColor: p.forest,
      labelStyle: TextStyle(
        fontFamily: nunito,
        fontWeight: FontWeight.w700,
        color: p.forest,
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
        backgroundColor: p.card,
        foregroundColor: p.forest,
        side: BorderSide(color: p.mintPale, width: 2),
        textStyle: const TextStyle(
          fontFamily: nunito,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: stadium,
        foregroundColor: p.forest,
        textStyle: const TextStyle(
          fontFamily: nunito,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: stadium,
        minimumSize: const Size(0, 50),
        backgroundColor: p.card,
        foregroundColor: p.ink,
        selectedBackgroundColor: p.mint,
        selectedForegroundColor: p.forest,
        side: BorderSide(color: p.mintPale, width: 2),
        textStyle: const TextStyle(
          fontFamily: nunito,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: p.mintPale, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: p.pine, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      titleTextStyle: display(24, color: p.forest),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? p.mint : Brand.forest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      contentTextStyle: const TextStyle(
        fontFamily: nunito,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: p.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      headerHeadlineStyle: display(28, color: p.forest),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
    ),
  );
}
