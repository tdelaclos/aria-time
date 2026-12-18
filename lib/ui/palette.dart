import 'package:material_ui/material_ui.dart';

/// Couleurs de marque, tirées de la maquette de référence.
abstract final class Brand {
  static const forest = Color(0xFF22504B);
  static const pine = Color(0xFF3C7D62);
  static const mint = Color(0xFF8FD49A);
  static const mintPale = Color(0xFFE1F0DF);
  static const terracotta = Color(0xFFCE874E);
  static const rust = Color(0xFFA85B30);
  static const sand = Color(0xFFE9B97F);
  static const sandPale = Color(0xFFF8E6CF);
  static const gold = Color(0xFFF2C46B);
  static const cream = Color(0xFFFFF8EC);
  static const ink = Color(0xFF16231F);
  static const muted = Color(0xFF5F6F69);
}

/// Univers de couleurs d'un écran : clair ou sombre, et vert (donneur) ou chaud (Aria).
///
/// Les noms gardent ceux de la palette d'origine pour rester lisibles ; en mode sombre,
/// chaque couleur prend l'équivalent adapté (par exemple `forest` devient un vert clair,
/// lisible sur fond sombre). On y accède avec `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.cream,
    required this.card,
    required this.forest,
    required this.pine,
    required this.mint,
    required this.mintPale,
    required this.terracotta,
    required this.sandPale,
    required this.warmText,
    required this.ink,
    required this.muted,
    required this.heroGradient,
    required this.warmGradient,
    required this.celebrationGradient,
    required this.shadow,
  });

  final bool isDark;

  /// Fond des écrans.
  final Color cream;

  /// Fond des cartes.
  final Color card;

  /// Titres, icônes et boutons principaux.
  final Color forest;

  /// Repères secondaires (traits du calendrier, icônes actives).
  final Color pine;

  /// Éléments sélectionnés.
  final Color mint;

  /// Fond teinté vert (pastilles, tuiles d'icône).
  final Color mintPale;

  /// Accent chaud (icônes des demandes, jour actuel du calendrier).
  final Color terracotta;

  /// Fond teinté chaud.
  final Color sandPale;

  /// Texte sur fond teinté chaud.
  final Color warmText;

  final Color ink;
  final Color muted;

  /// En-tête des accueils : vert pour le donneur, chaud pour Aria.
  final LinearGradient heroGradient;

  /// Actions principales et badge : la couleur complémentaire de l'en-tête.
  final LinearGradient warmGradient;

  /// En-tête d'un jour de pause et écran de confirmation : doré, ensoleillé.
  final LinearGradient celebrationGradient;

  final Color shadow;

  /// Ombre douce et teintée, pour les cartes qui « flottent ».
  List<BoxShadow> softShadow([double opacity = 0.12]) => [
    BoxShadow(
      color: shadow.withValues(alpha: isDark ? opacity * 2.5 : opacity),
      blurRadius: 30,
      offset: const Offset(0, 12),
    ),
  ];

  /// Couleur dominante du dégradé d'action, pour les ombres colorées.
  Color get actionShadow => warmGradient.colors.last;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      (other == null || t < 0.5) ? this : other;
}

LinearGradient _diag(List<Color> colors) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: colors,
);

final _green = _diag(const [Brand.forest, Brand.pine]);
final _greenDark = _diag(const [Color(0xFF0F2E2A), Color(0xFF1E4C3F)]);
final _warmHero = _diag(const [Color(0xFFD99556), Brand.rust]);
final _warmHeroDark = _diag(const [Color(0xFF5A3620), Color(0xFF8A5230)]);
final _warmAction = _diag(const [Brand.sand, Brand.terracotta]);
final _warmActionDark = _diag(const [Color(0xFFD9A46B), Color(0xFFB8733F)]);
final _greenAction = _diag(const [Brand.pine, Brand.forest]);
final _greenActionDark = _diag(const [Color(0xFF4E9A78), Color(0xFF2F6E58)]);
final _sunny = _diag(const [Brand.gold, Color(0xFFE08A4A)]);
final _sunnyDark = _diag(const [Color(0xFF7A5420), Color(0xFF9A5A2A)]);

/// Palette d'un écran. [warmHero] : l'univers d'Aria, en-tête chaud et actions vertes.
AppPalette paletteFor(Brightness brightness, {bool warmHero = false}) {
  final dark = brightness == Brightness.dark;
  final hero = warmHero
      ? (dark ? _warmHeroDark : _warmHero)
      : (dark ? _greenDark : _green);
  final action = warmHero
      ? (dark ? _greenActionDark : _greenAction)
      : (dark ? _warmActionDark : _warmAction);
  if (!dark) {
    return AppPalette(
      isDark: false,
      cream: Brand.cream,
      card: Colors.white,
      forest: Brand.forest,
      pine: Brand.pine,
      mint: Brand.mint,
      mintPale: Brand.mintPale,
      terracotta: Brand.terracotta,
      sandPale: Brand.sandPale,
      warmText: const Color(0xFF7A4A22),
      ink: Brand.ink,
      muted: Brand.muted,
      heroGradient: hero,
      warmGradient: action,
      celebrationGradient: _sunny,
      shadow: Brand.forest,
    );
  }
  return AppPalette(
    isDark: true,
    cream: const Color(0xFF0E1715),
    card: const Color(0xFF18241F),
    forest: const Color(0xFFB9E3C0),
    pine: Brand.mint,
    mint: const Color(0xFF2F6250),
    mintPale: const Color(0xFF1F3A31),
    terracotta: const Color(0xFFE6A46C),
    sandPale: const Color(0xFF3A2A1E),
    warmText: Brand.sand,
    ink: const Color(0xFFE7EFEA),
    muted: const Color(0xFF93A69F),
    heroGradient: hero,
    warmGradient: action,
    celebrationGradient: _sunnyDark,
    shadow: Colors.black,
  );
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

/// Police des titres et des chiffres : ronde et généreuse.
/// Sans [color], le texte prend la couleur du texte courant.
TextStyle display(
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w600,
}) => TextStyle(
  fontFamily: 'Fredoka',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.1,
);
