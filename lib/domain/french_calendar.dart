/// Jours ouvrés et jours fériés français (métropole).
library;

/// Dimanche de Pâques (algorithme grégorien anonyme, dit de Meeus/Jones/Butcher).
DateTime easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final day = ((h + l - 7 * m + 114) % 31) + 1;
  return DateTime(year, month, day);
}

final Map<int, Map<DateTime, String>> _cache = {};

/// Les 11 jours fériés nationaux de l'année, avec leur nom.
Map<DateTime, String> frenchHolidays(int year) {
  return _cache.putIfAbsent(year, () {
    final easter = easterSunday(year);
    DateTime plus(int days) =>
        DateTime(easter.year, easter.month, easter.day + days);
    return {
      DateTime(year, 1, 1): 'Jour de l\'an',
      plus(1): 'Lundi de Pâques',
      DateTime(year, 5, 1): 'Fête du Travail',
      DateTime(year, 5, 8): 'Victoire 1945',
      plus(39): 'Ascension',
      plus(50): 'Lundi de Pentecôte',
      DateTime(year, 7, 14): 'Fête nationale',
      DateTime(year, 8, 15): 'Assomption',
      DateTime(year, 11, 1): 'Toussaint',
      DateTime(year, 11, 11): 'Armistice 1918',
      DateTime(year, 12, 25): 'Noël',
    };
  });
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Nom du jour férié, ou `null` si ce n'en est pas un.
String? holidayName(DateTime d) => frenchHolidays(d.year)[_day(d)];

bool isHoliday(DateTime d) => holidayName(d) != null;

bool isWeekend(DateTime d) =>
    d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

/// Jour réservable avec des crédits normaux : ni week-end, ni férié.
bool isWorkingDay(DateTime d) => !isWeekend(d) && !isHoliday(d);
