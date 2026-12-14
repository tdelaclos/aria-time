import 'package:intl/intl.dart';

import '../../domain/booking_rules.dart';
import '../../domain/half_day.dart';

final _day = DateFormat('EEE d MMM', 'fr_FR');
final _dayLong = DateFormat('EEEE d MMMM', 'fr_FR');
final _dateTime = DateFormat('d MMM à HH:mm', 'fr_FR');

/// « lun. 15 déc. »
String formatDay(DateTime d) => _day.format(d);

/// « lundi 15 décembre »
String formatDayLong(DateTime d) => _dayLong.format(d);

/// « 15 déc. à 21:38 »
String formatDateTime(DateTime d) => _dateTime.format(d);

/// « lun. 15 déc. matin »
String formatSlot(Slot s) => '${formatDay(s.date)} ${s.half.label}';

/// Période lisible : « lun. 15 déc. (journée) », « du lun. 15 déc. après-midi au mer. 17 déc. matin »…
String formatPeriod(Period p) {
  if (p.start == p.end) return formatSlot(p.start);
  if (p.start.date == p.end.date) {
    return '${formatDay(p.start.date)} (journée)';
  }
  final from = p.start.half == Half.am
      ? formatDay(p.start.date)
      : formatSlot(p.start);
  final to = p.end.half == Half.pm ? formatDay(p.end.date) : formatSlot(p.end);
  return 'du $from au $to';
}

/// « 1 demi-journée », « 3 demi-journées (1,5 j) », « 4 demi-journées (2 j) »
String formatCredits(int halfDays) {
  if (halfDays == 0) return '0 demi-journée';
  if (halfDays == 1) return '1 demi-journée';
  return '$halfDays demi-journées (${formatDays(halfDays)})';
}

/// « 1,5 j », « 2 j »
String formatDays(int halfDays) {
  final whole = halfDays ~/ 2;
  return halfDays.isEven ? '$whole j' : '$whole,5 j';
}
