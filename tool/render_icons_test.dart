// Dessine les icônes de l'application (sablier sur dégradé sable → terracotta).
//
//   flutter test tool/render_icons_test.dart
//   dart run flutter_launcher_icons
//
// Produit assets/icon/*.png (icône de lancement) et les icônes de notification
// android/app/src/main/res/drawable-*/ic_stat_hourglass.png.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:aria_time/ui/palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _glyph = Icons.hourglass_top_rounded;

Future<void> _loadIconFont() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final bytes = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytesSync();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
}

/// Dessine une image carrée de [size] pixels et l'écrit en PNG.
Future<void> _render(
  String path,
  double size, {
  required bool background,
  required double glyphRatio,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final rect = Rect.fromLTWH(0, 0, size, size);
  if (background) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = paletteFor(Brightness.light).warmGradient.createShader(rect),
    );
  }
  if (glyphRatio > 0) {
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(_glyph.codePoint),
        style: TextStyle(
          fontFamily: _glyph.fontFamily,
          package: _glyph.fontPackage,
          fontSize: size * glyphRatio,
          color: Colors.white,
        ),
      ),
    )..layout();
    painter.paint(
      canvas,
      Offset((size - painter.width) / 2, (size - painter.height) / 2),
    );
  }
  final image = await recorder.endRecording().toImage(
    size.round(),
    size.round(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  testWidgets('icônes', (tester) async {
    await tester.runAsync(() async {
      await _loadIconFont();

      // Icône de lancement classique : sablier sur le dégradé, plein cadre.
      await _render(
        'assets/icon/icon.png',
        1024,
        background: true,
        glyphRatio: 0.62,
      );
      // Icône adaptative : fond et premier plan séparés. flutter_launcher_icons ajoute
      // une marge de 16 % autour du premier plan : le sablier reste dans la zone sûre.
      await _render(
        'assets/icon/background.png',
        1024,
        background: true,
        glyphRatio: 0,
      );
      await _render(
        'assets/icon/foreground.png',
        1024,
        background: false,
        glyphRatio: 0.6,
      );

      // Icône de notification : silhouette blanche sur fond transparent, 24 dp.
      const densities = {
        'mdpi': 24.0,
        'hdpi': 36.0,
        'xhdpi': 48.0,
        'xxhdpi': 72.0,
        'xxxhdpi': 96.0,
      };
      for (final MapEntry(key: density, value: px) in densities.entries) {
        await _render(
          'android/app/src/main/res/drawable-$density/ic_stat_hourglass.png',
          px,
          background: false,
          glyphRatio: 0.92,
        );
      }
    });
  });
}
