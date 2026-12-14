/// Demi-journées : l'unité de base des crédits.
///
/// Une [Slot] désigne une demi-journée précise (date + matin/après-midi).
/// Elle se sérialise en clé texte triable, ex. `2026-12-15-am`.
library;

/// Matin ou après-midi.
enum Half {
  am,
  pm;

  String get label => this == Half.am ? 'matin' : 'après-midi';
}

/// Heure de début du matin (heure locale du téléphone).
const int morningStartHour = 8;

/// Heure de début de l'après-midi (heure locale du téléphone).
const int afternoonStartHour = 13;

/// Une demi-journée précise.
class Slot implements Comparable<Slot> {
  Slot(DateTime day, this.half) : date = DateTime(day.year, day.month, day.day);

  /// Date, sans l'heure.
  final DateTime date;
  final Half half;

  /// Numéro de jour indépendant des changements d'heure.
  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// Position absolue de la demi-journée : deux positions par jour.
  int get index => _dayNumber(date) * 2 + half.index;

  /// Demi-journée suivante.
  Slot next() => half == Half.am
      ? Slot(date, Half.pm)
      : Slot(DateTime(date.year, date.month, date.day + 1), Half.am);

  /// Moment où la demi-journée commence.
  DateTime get startsAt => DateTime(
        date.year,
        date.month,
        date.day,
        half == Half.am ? morningStartHour : afternoonStartHour,
      );

  /// Clé texte triable, ex. `2026-12-15-am`.
  String get key => '${dateKey(date)}-${half.name}';

  static Slot fromKey(String key) {
    final parts = key.split('-');
    if (parts.length != 4) {
      throw FormatException('Clé de demi-journée invalide : $key');
    }
    return Slot(
      DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2])),
      Half.values.byName(parts[3]),
    );
  }

  @override
  int compareTo(Slot other) => index.compareTo(other.index);

  bool operator <(Slot other) => index < other.index;
  bool operator <=(Slot other) => index <= other.index;
  bool operator >(Slot other) => index > other.index;
  bool operator >=(Slot other) => index >= other.index;

  @override
  bool operator ==(Object other) => other is Slot && other.index == index;

  @override
  int get hashCode => index.hashCode;

  @override
  String toString() => key;
}

/// Date au format `AAAA-MM-JJ`.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Lit une date au format `AAAA-MM-JJ`.
DateTime parseDateKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Toutes les demi-journées de [start] à [end] inclus.
Iterable<Slot> slotsBetween(Slot start, Slot end) sync* {
  for (var s = start; s <= end; s = s.next()) {
    yield s;
  }
}
