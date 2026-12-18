/// Salutations selon l'heure et compte à rebours vers une pause.
/// Sans dépendance à Flutter : couvert par test/moments_test.dart.
library;

import 'booking_rules.dart';
import 'half_day.dart';

enum DayMoment { morning, afternoon, evening, night }

/// Moment de la journée : matin (5 h–12 h), après-midi (12 h–18 h), soir (18 h–23 h), nuit.
DayMoment momentOf(DateTime now) => switch (now.hour) {
  >= 5 && < 12 => DayMoment.morning,
  >= 12 && < 18 => DayMoment.afternoon,
  >= 18 && < 23 => DayMoment.evening,
  _ => DayMoment.night,
};

String greetingFor(DayMoment m) => switch (m) {
  DayMoment.morning => 'Bonjour',
  DayMoment.afternoon => 'Bon après-midi',
  DayMoment.evening => 'Bonsoir',
  DayMoment.night => 'Bonne nuit',
};

/// Sous-titre de l'accueil d'Aria, selon le moment.
String ariaSubtitleFor(DayMoment m) => switch (m) {
  DayMoment.morning => 'Ce temps est pour toi.',
  DayMoment.afternoon => 'Une pause te ferait du bien ?',
  DayMoment.evening => 'Prends le temps de souffler.',
  DayMoment.night => 'Repose-toi bien.',
};

int _dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Vrai si la période couvre aujourd'hui (même une seule demi-journée).
bool coversToday(Period p, DateTime now) => p.touchesDay(now);

/// Compte à rebours vers une pause qui commence par [start].
class Countdown {
  const Countdown(this.label, this.progress);

  /// « Ce matin », « Cet après-midi », « Demain », « Dans 3 jours ».
  final String label;

  /// Avancement de 0 à 1 entre la réservation et le début de la pause.
  final double progress;
}

/// [bookedAt] : date de la réservation, pour remplir la jauge. Sans elle, la jauge
/// se remplit sur les 14 derniers jours.
Countdown countdownTo(Slot start, DateTime now, {DateTime? bookedAt}) {
  final days = _dayNumber(start.date) - _dayNumber(now);
  final label = switch (days) {
    <= 0 => start.half == Half.am ? 'Ce matin' : 'Cet après-midi',
    1 => 'Demain',
    _ => 'Dans $days jours',
  };
  final target = start.startsAt;
  double progress;
  if (bookedAt != null && target.isAfter(bookedAt)) {
    progress =
        now.difference(bookedAt).inMinutes /
        target.difference(bookedAt).inMinutes;
  } else {
    progress = 1 - target.difference(now).inHours / (14 * 24);
  }
  return Countdown(label, progress.clamp(0.04, 1.0));
}
