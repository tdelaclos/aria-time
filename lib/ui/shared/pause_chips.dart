/// Pastilles sous le solde : compte à rebours vers la prochaine pause, ou pause en cours.
library;

import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../../domain/half_day.dart';
import '../../domain/moments.dart';
import '../palette.dart';
import 'decor.dart';
import 'format.dart';

/// Les réservations qui comptent pour l'accueil : la pause du jour et la suivante.
({Booking? today, Booking? next}) pausesOf(DataHub hub, DateTime now) {
  final active =
      hub.bookings
          .where(
            (b) =>
                b.occupies &&
                !b.archived &&
                !b.end.date.isBefore(DateTime(now.year, now.month, now.day)),
          )
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  final today = active.where((b) => coversToday(b.period, now)).firstOrNull;
  final next = active
      .where(
        (b) => b.start.date.isAfter(DateTime(now.year, now.month, now.day)),
      )
      .firstOrNull;
  return (today: today, next: next);
}

/// « Prochaine pause · Dans 3 jours », avec une jauge qui se remplit à l'approche.
class CountdownChip extends StatelessWidget {
  const CountdownChip({
    super.key,
    required this.booking,
    this.prefix = 'Prochaine pause',
  });

  final Booking booking;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = countdownTo(
      booking.start,
      DateTime.now(),
      bookedAt: booking.createdAt,
    );
    return BlobChip(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.hourglass_top_rounded, size: 18, color: p.forest),
              const SizedBox(width: 6),
              Text('$prefix · ${c.label}'),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 200,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: c.progress),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 7,
                  backgroundColor: p.card.withValues(alpha: 0.7),
                  color: p.pine,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatPeriod(booking.period),
            style: TextStyle(
              fontSize: 12,
              color: p.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// « Pause en cours · jusqu'à mer. 23 déc. »
class PauseTodayChip extends StatelessWidget {
  const PauseTodayChip({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final end = booking.end;
    final now = DateTime.now();
    final endsToday = end.date == DateTime(now.year, now.month, now.day);
    final until = endsToday
        ? (end.half == Half.am ? 'jusqu\'à midi' : 'jusqu\'à ce soir')
        : 'jusqu\'au ${formatSlot(end)}';
    return BlobChip(
      warm: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('☀️'),
          const SizedBox(width: 8),
          Flexible(
            child: Text('Pause en cours · $until', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
