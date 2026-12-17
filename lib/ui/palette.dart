import 'package:material_ui/material_ui.dart';

/// Palette graphique, tirée de la maquette de référence (vert forêt, menthe, terracotta, sable).
abstract final class Palette {
  // Verts
  static const forest = Color(0xFF22504B);
  static const pine = Color(0xFF3C7D62);
  static const mint = Color(0xFF8FD49A);
  static const mintPale = Color(0xFFE1F0DF);

  // Tons chauds
  static const terracotta = Color(0xFFCE874E);
  static const sand = Color(0xFFE9B97F);
  static const sandPale = Color(0xFFF8E6CF);
  static const cream = Color(0xFFFFF8EC);

  // Texte
  static const ink = Color(0xFF16231F);
  static const muted = Color(0xFF5F6F69);

  /// Fond de l'en-tête : du vert forêt au vert pin.
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [forest, pine],
  );

  /// Actions principales et badges : du sable au terracotta.
  static const warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sand, terracotta],
  );

  /// Ombre douce et teintée, pour les cartes qui « flottent ».
  static List<BoxShadow> softShadow([double opacity = 0.12]) => [
    BoxShadow(
      color: forest.withValues(alpha: opacity),
      blurRadius: 30,
      offset: const Offset(0, 12),
    ),
  ];
}

/// Police des titres et des chiffres : ronde et généreuse.
TextStyle display(
  double size, {
  Color color = Palette.forest,
  FontWeight weight = FontWeight.w600,
}) => TextStyle(
  fontFamily: 'Fredoka',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.1,
);
