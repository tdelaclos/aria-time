/// Vue d'ensemble mensuelle : demi-journées réservées, demandes de tâches, jours non ouvrés.
library;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../../domain/french_calendar.dart';
import '../../domain/half_day.dart';
import '../palette.dart';
import 'agenda.dart';
import 'decor.dart';
import 'format.dart';
import 'home_shell.dart';

final _monthFormat = DateFormat('MMMM y', 'fr_FR');
const _weekdays = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

/// Calendrier du mois, avec le détail du jour sélectionné en dessous.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({super.key, this.canCancel = false});

  /// Aria seulement : permet d'annuler depuis le détail d'une entrée.
  final bool canCancel;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
    _month = DateTime(now.year, now.month);
  }

  void _shiftMonth(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);

    // Demi-journées réservées (réservations qui consomment encore des crédits).
    final booked = <Slot>{};
    for (final b in hub.bookings.where((b) => b.occupies && !b.archived)) {
      booked.addAll(slotsBetween(b.start, b.end));
    }
    // Jours avec une demande de tâches active.
    final requestDays = {
      for (final r in hub.requests)
        if (r.status == EntryStatus.active && !r.archived) dateKey(r.day),
    };

    final first = DateTime(_month.year, _month.month);
    final offset = first.weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final rows = ((offset + daysInMonth) / 7).ceil();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final title = _monthFormat.format(_month);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: Palette.softShadow(0.14),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _RoundArrow(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => _shiftMonth(-1),
                  ),
                  Expanded(
                    child: Text(
                      title[0].toUpperCase() + title.substring(1),
                      textAlign: TextAlign.center,
                      style: display(22),
                    ),
                  ),
                  _RoundArrow(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => _shiftMonth(1),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (final w in _weekdays)
                    Expanded(
                      child: Text(
                        w,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Palette.muted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (var row = 0; row < rows; row++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final n = row * 7 + col - offset + 1;
                            if (n < 1 || n > daysInMonth) {
                              return const AspectRatio(aspectRatio: 0.82);
                            }
                            final day = DateTime(_month.year, _month.month, n);
                            return _DayCell(
                              day: day,
                              am: booked.contains(Slot(day, Half.am)),
                              pm: booked.contains(Slot(day, Half.pm)),
                              request: requestDays.contains(dateKey(day)),
                              off: !isWorkingDay(day),
                              isToday: day == today,
                              isSelected: day == _selected,
                              onTap: () => setState(() => _selected = day),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              const _Legend(),
            ],
          ),
        ),
        ..._dayDetails(hub),
      ],
    );
  }

  List<Widget> _dayDetails(DataHub hub) {
    // Avec une date très ancienne, « à venir » contient toutes les entrées non annulées.
    final entries = splitAgenda(hub, DateTime(2000)).upcoming.where((e) {
      final d = _selected;
      return !d.isBefore(e.firstDay) && !d.isAfter(e.lastDay);
    }).toList();
    final holiday = holidayName(_selected);
    return [
      SectionTitle(
        formatDayLong(_selected)[0].toUpperCase() +
            formatDayLong(_selected).substring(1),
        trailing: holiday ?? (isWeekend(_selected) ? 'Week-end' : null),
      ),
      if (entries.isEmpty)
        const EmptyState(
          icon: Icons.wb_sunny_rounded,
          text: 'Rien de prévu ce jour-là.',
        ),
      for (final e in entries)
        AgendaTile(entry: e, canCancel: widget.canCancel),
    ];
  }
}

class _RoundArrow extends StatelessWidget {
  const _RoundArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Palette.mintPale,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Palette.forest),
        ),
      ),
    );
  }
}

/// Une case du calendrier : le numéro du jour, deux traits pour le matin et l'après-midi,
/// et un point terracotta s'il y a une demande de tâches.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.am,
    required this.pm,
    required this.request,
    required this.off,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final bool am;
  final bool pm;
  final bool request;
  final bool off;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final full = am && pm;
    final Color bg = isSelected
        ? Palette.forest
        : full
        ? Palette.mintPale
        : Colors.transparent;
    final Color numberColor = isSelected
        ? Colors.white
        : off
        ? Palette.muted.withValues(alpha: 0.5)
        : Palette.ink;
    final Color barOn = isSelected ? Palette.mint : Palette.pine;

    Widget bar(bool on) => Container(
      width: 11,
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: on ? barOn : Colors.transparent,
        borderRadius: BorderRadius.circular(3),
      ),
    );

    return AspectRatio(
      aspectRatio: 0.82,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: isToday && !isSelected
                ? Border.all(color: Palette.terracotta, width: 2)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${day.day}',
                style: display(17, color: numberColor, weight: FontWeight.w600),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [bar(am), bar(pm)],
              ),
              const SizedBox(height: 4),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: request ? Palette.terracotta : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Palette.muted,
          ),
        ),
      ],
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 6,
      children: [
        item(
          Container(
            width: 14,
            height: 5,
            decoration: BoxDecoration(
              color: Palette.pine,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          'Matin / aprèm réservé',
        ),
        item(
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: Palette.terracotta,
              shape: BoxShape.circle,
            ),
          ),
          'Demande de tâches',
        ),
        item(
          Text(
            '12',
            style: display(13, color: Palette.muted.withValues(alpha: 0.5)),
          ),
          'Week-end, férié',
        ),
      ],
    );
  }
}
