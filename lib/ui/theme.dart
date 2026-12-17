import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF6B4EA2);

/// Thème de l'application, clair ou sombre selon le réglage du téléphone.
ThemeData appTheme(Brightness brightness) => ThemeData(
      colorSchemeSeed: _seed,
      brightness: brightness,
      useMaterial3: true,
    );
