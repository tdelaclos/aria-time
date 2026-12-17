/// Réservations et demandes de tâches, affichées ensemble dans une même liste.
library;

import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../../domain/booking_rules.dart';
import '../palette.dart';
import 'decor.dart';
import 'format.dart';

/// Une ligne d'agenda : une réservation ou une demande de tâches.
sealed class AgendaEntry {
  const AgendaEntry();

  DateTime get firstDay;
  DateTime get lastDay;
  EntryStatus get status;
  List<TaskRef> get tasks;
  Set<String> get doneTaskIds;
  String? get note;

  /// Annulée sans rien consommer : n'apparaît que dans l'historique.
  bool get isVoid;

  bool isUpcoming(DateTime now) =>
      !isVoid && !lastDay.isBefore(DateTime(now.year, now.month, now.day));
}

class BookingEntry extends AgendaEntry {
  const BookingEntry(this.booking);
  final Booking booking;

  @override
  DateTime get firstDay => booking.start.date;
  @override
  DateTime get lastDay => booking.end.date;
  @override
  EntryStatus get status => booking.status;
  @override
  List<TaskRef> get tasks => booking.tasks;
  @override
  Set<String> get doneTaskIds => booking.doneTaskIds;
  @override
  String? get note => booking.note;
  @override
  bool get isVoid =>
      booking.status == EntryStatus.cancelled && booking.cost == 0;
}

class RequestEntry extends AgendaEntry {
  const RequestEntry(this.request);
  final TaskRequest request;

  @override
  DateTime get firstDay => request.day;
  @override
  DateTime get lastDay => request.day;
  @override
  EntryStatus get status => request.status;
  @override
  List<TaskRef> get tasks => request.tasks;
  @override
  Set<String> get doneTaskIds => request.doneTaskIds;
  @override
  String? get note => request.note;
  @override
  bool get isVoid => request.status == EntryStatus.cancelled;
}

/// Sépare les entrées à venir (ordre chronologique) de l'historique (plus récent d'abord).
({List<AgendaEntry> upcoming, List<AgendaEntry> history}) splitAgenda(
  DataHub hub,
  DateTime now,
) {
  final all = <AgendaEntry>[
    ...hub.bookings.map(BookingEntry.new),
    ...hub.requests.map(RequestEntry.new),
  ];
  final upcoming = all.where((e) => e.isUpcoming(now)).toList()
    ..sort((a, b) => a.firstDay.compareTo(b.firstDay));
  final history = all.where((e) => !e.isUpcoming(now)).toList()
    ..sort((a, b) => b.firstDay.compareTo(a.firstDay));
  return (upcoming: upcoming, history: history);
}

/// Carte d'une entrée d'agenda. [canCancel] : Aria seulement.
class AgendaTile extends StatelessWidget {
  const AgendaTile({super.key, required this.entry, this.canCancel = false});

  final AgendaEntry entry;
  final bool canCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = entry;
    final (icon, title, subtitle) = switch (e) {
      BookingEntry(:final booking) => (
        Icons.event_available_rounded,
        formatPeriod(booking.period),
        _bookingSubtitle(booking),
      ),
      RequestEntry(:final request) => (
        Icons.checklist_rounded,
        formatDay(request.day),
        request.status == EntryStatus.cancelled
            ? 'Demande de tâches · annulée'
            : 'Demande de tâches · sans crédit',
      ),
    };
    final faded = e.isVoid;
    final warm = e is RequestEntry;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => DataScope(
              hub: DataScope.read(context),
              child: _EntrySheet(entry: e, canCancel: canCancel),
            ),
          ),
          child: Opacity(
            opacity: faded ? 0.5 : 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconTile(icon: icon, warm: warm),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(subtitle, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Palette.muted,
                      ),
                    ],
                  ),
                  if (e.tasks.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in e.tasks)
                          TaskPill(
                            label: t.label,
                            done: e.doneTaskIds.contains(t.id),
                            warm: warm,
                          ),
                      ],
                    ),
                  ],
                  if (e.note != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      '« ${e.note} »',
                      style: const TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Palette.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _bookingSubtitle(Booking b) {
    if (b.status == EntryStatus.active) return formatCredits(b.cost);
    if (b.cost == 0) {
      return 'Annulée · ${formatCredits(b.refund ?? 0)} rendue(s)';
    }
    return 'Écourtée · ${formatCredits(b.cost)} utilisée(s), '
        '${b.refund ?? 0} rendue(s)';
  }
}

/// Petite pastille de tâche, cochée ou non.
class TaskPill extends StatelessWidget {
  const TaskPill({
    super.key,
    required this.label,
    this.done = false,
    this.warm = false,
  });

  final String label;
  final bool done;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final bg = done
        ? Palette.mint
        : (warm ? Palette.sandPale : Palette.mintPale);
    final fg = warm && !done ? const Color(0xFF7A4A22) : Palette.forest;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) ...[
            Icon(Icons.check_rounded, size: 16, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Détail d'une entrée : cocher les tâches faites, annuler.
class _EntrySheet extends StatelessWidget {
  const _EntrySheet({required this.entry, required this.canCancel});

  final AgendaEntry entry;
  final bool canCancel;

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    // Relit l'entrée à jour depuis le hub, pour refléter les cases cochées.
    final e = _fresh(hub);
    final theme = Theme.of(context);
    final now = DateTime.now();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(switch (e) {
              BookingEntry(:final booking) => formatPeriod(booking.period),
              RequestEntry(:final request) => formatDayLong(request.day),
            }, style: theme.textTheme.titleLarge),
            if (e.note != null) ...[
              const SizedBox(height: 8),
              Text('« ${e.note} »'),
            ],
            const SizedBox(height: 12),
            if (e.tasks.isEmpty)
              const Text('Aucune tâche associée.')
            else
              for (final t in e.tasks)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.label),
                  value: e.doneTaskIds.contains(t.id),
                  onChanged: e.isVoid
                      ? null
                      : (v) => switch (e) {
                          BookingEntry(:final booking) =>
                            hub.repo.setBookingTaskDone(
                              booking,
                              t.id,
                              v ?? false,
                            ),
                          RequestEntry(:final request) =>
                            hub.repo.setRequestTaskDone(
                              request,
                              t.id,
                              v ?? false,
                            ),
                        },
                ),
            if (canCancel && e.status == EntryStatus.active) ...[
              const SizedBox(height: 12),
              _CancelButton(entry: e, now: now),
            ],
          ],
        ),
      ),
    );
  }

  AgendaEntry _fresh(DataHub hub) => switch (entry) {
    BookingEntry(:final booking) => BookingEntry(
      hub.bookings.firstWhere((b) => b.id == booking.id, orElse: () => booking),
    ),
    RequestEntry(:final request) => RequestEntry(
      hub.requests.firstWhere((r) => r.id == request.id, orElse: () => request),
    ),
  };
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.entry, required this.now});

  final AgendaEntry entry;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final String message;
    final Future<void> Function() action;

    switch (entry) {
      case BookingEntry(:final booking):
        final outcome = cancelAt(booking.period, now);
        if (outcome == null) {
          return const Text(
            'Toutes les demi-journées sont entamées : plus rien à annuler.',
          );
        }
        message = outcome.isFull
            ? 'La réservation sera annulée et ${formatCredits(outcome.refund)} '
                  'te seront rendues.'
            : 'La réservation sera écourtée : ${formatCredits(outcome.newCost)} '
                  'restent utilisées et ${formatCredits(outcome.refund)} te seront rendues.';
        action = () => hub.repo.cancelBooking(booking, outcome);
      case RequestEntry(:final request):
        if (request.day.isBefore(DateTime(now.year, now.month, now.day))) {
          return const SizedBox.shrink();
        }
        message = 'La demande de tâches sera annulée.';
        action = () => hub.repo.cancelTaskRequest(request);
    }

    return OutlinedButton.icon(
      icon: const Icon(Icons.cancel_outlined),
      label: const Text('Annuler'),
      style: OutlinedButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
      onPressed: () async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Annuler ?'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Non'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Oui, annuler'),
              ),
            ],
          ),
        );
        if (ok != true) return;
        await action();
        if (context.mounted) Navigator.pop(context);
      },
    );
  }
}
