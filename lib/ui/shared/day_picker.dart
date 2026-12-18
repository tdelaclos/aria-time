import 'package:material_ui/material_ui.dart';

import '../../domain/half_day.dart';
import '../palette.dart';
import 'format.dart';

DateTime today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Premier jour à partir de [from] (inclus) qui respecte [allowed], sur un an maximum.
DateTime? firstAllowedDay(DateTime from, bool Function(DateTime) allowed) {
  for (var i = 0; i < 366; i++) {
    final d = DateTime(from.year, from.month, from.day + i);
    if (allowed(d)) return d;
  }
  return null;
}

/// Calendrier limité aux jours autorisés, de aujourd'hui à dans un an.
Future<DateTime?> pickDay(
  BuildContext context, {
  required DateTime initial,
  required bool Function(DateTime) allowed,
  DateTime? first,
}) {
  final firstDate = first ?? today();
  final lastDate = DateTime(firstDate.year + 1, firstDate.month, firstDate.day);
  // showDatePicker exige que le jour initial soit autorisé.
  final init = allowed(initial) && !initial.isBefore(firstDate)
      ? initial
      : firstAllowedDay(firstDate, allowed) ?? firstDate;
  return showDatePicker(
    context: context,
    initialDate: init,
    firstDate: firstDate,
    lastDate: lastDate,
    selectableDayPredicate: allowed,
    locale: const Locale('fr', 'FR'),
  );
}

/// Ligne « Début / Fin » : un jour + matin/après-midi.
class SlotField extends StatelessWidget {
  const SlotField({
    super.key,
    required this.label,
    required this.day,
    required this.half,
    required this.onPickDay,
    required this.onHalf,
  });

  final String label;
  final DateTime? day;
  final Half half;
  final VoidCallback onPickDay;
  final ValueChanged<Half> onHalf;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: context.palette.muted,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(day == null ? 'Choisir' : formatDay(day!)),
                onPressed: onPickDay,
              ),
            ),
            const SizedBox(width: 8),
            SegmentedButton<Half>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: Half.am, label: Text('Matin')),
                ButtonSegment(value: Half.pm, label: Text('Aprèm')),
              ],
              selected: {half},
              onSelectionChanged: (s) => onHalf(s.first),
            ),
          ],
        ),
      ],
    );
  }
}
