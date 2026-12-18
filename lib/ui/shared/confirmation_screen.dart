/// Écran plein de confirmation, après une réservation ou une demande de tâches.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../palette.dart';
import 'agenda.dart';
import 'motion.dart';

/// Une ligne du récapitulatif.
class ConfirmationLine {
  const ConfirmationLine(this.icon, this.text);
  final IconData icon;
  final String text;
}

class ConfirmationScreen extends StatefulWidget {
  const ConfirmationScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.lines,
    this.tasks = const [],
  });

  final String title;
  final String subtitle;
  final List<ConfirmationLine> lines;
  final List<String> tasks;

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _burst.forward();
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: p.celebrationGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                const Spacer(),
                // Coche qui rebondit, entourée d'une gerbe de confettis.
                SizedBox(
                  width: 240,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _burst,
                          builder: (context, _) =>
                              CustomPaint(painter: _BurstPainter(_burst.value)),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.elasticOut,
                        builder: (context, t, child) =>
                            Transform.scale(scale: t, child: child),
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 64,
                            color: Brand.forest,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  index: 2,
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: display(
                      38,
                      color: Colors.white,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FadeSlideIn(
                  index: 3,
                  child: Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                FadeSlideIn(
                  index: 4,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: p.softShadow(0.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final line in widget.lines)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Icon(line.icon, color: p.pine, size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    line.text,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: p.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (widget.tasks.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final t in widget.tasks) TaskPill(label: t),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 2),
                FadeSlideIn(
                  index: 6,
                  child: Pressable(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Text(
                        'Retour à l\'accueil',
                        style: display(19, color: Brand.forest),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gerbe de confettis qui s'éloignent du centre en s'estompant.
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);

  final double t;

  static const _colors = [
    Colors.white,
    Brand.forest,
    Brand.mint,
    Brand.rust,
    Colors.white,
    Brand.pine,
  ];
  static final _seeds = List.generate(22, (i) {
    final r = math.Random(i * 7 + 3);
    return (
      angle: i / 22 * 2 * math.pi + r.nextDouble() * 0.3,
      speed: 0.6 + r.nextDouble() * 0.5,
      size: 4 + r.nextDouble() * 5,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    final eased = Curves.easeOutCubic.transform(t);
    final fade = (1 - t * t).clamp(0.0, 1.0);
    for (var i = 0; i < _seeds.length; i++) {
      final s = _seeds[i];
      final distance = 50 + 70 * eased * s.speed;
      final pos =
          center +
          Offset(math.cos(s.angle), math.sin(s.angle)) * distance +
          Offset(0, 30 * t * t);
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: fade);
      if (i.isEven) {
        canvas.drawCircle(pos, s.size / 2, paint);
      } else {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(s.angle + t * 6);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: s.size * 1.6,
              height: s.size * 0.7,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) => oldDelegate.t != t;
}
