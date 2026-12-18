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
  // Les entrées archivées (« Effacer l'historique ») ne s'affichent plus nulle part.
  final all = <AgendaEntry>[
    ...hub.bookings.where((b) => !b.archived).map(BookingEntry.new),
    ...hub.requests.where((r) => !r.archived).map(RequestEntry.new),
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
        color: context.palette.card,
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
                      Icon(
                        Icons.chevron_right_rounded,
                        color: context.palette.muted,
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
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: context.palette.muted,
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

/// Ligne de tâche dans le détail : case « faite » et, pour Aria, bouton pour la retirer.
class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.label,
    required this.done,
    required this.onDone,
    required this.onRemove,
  });

  final String label;
  final bool done;
  final ValueChanged<bool>? onDone;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Checkbox(
            value: done,
            onChanged: onDone == null ? null : (v) => onDone!(v ?? false),
          ),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                decoration: done ? TextDecoration.lineThrough : null,
                color: done ? context.palette.muted : context.palette.ink,
              ),
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: 'Retirer cette tâche',
              icon: Icon(Icons.close_rounded, color: context.palette.muted),
              onPressed: onRemove,
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );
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
        ? context.palette.mint
        : (warm ? context.palette.sandPale : context.palette.mintPale);
    final fg = warm && !done
        ? context.palette.warmText
        : context.palette.forest;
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
                _TaskRow(
                  label: t.label,
                  done: e.doneTaskIds.contains(t.id),
                  onDone: e.isVoid
                      ? null
                      : (v) => switch (e) {
                          BookingEntry(:final booking) =>
                            hub.repo.setBookingTaskDone(booking, t.id, v),
                          RequestEntry(:final request) =>
                            hub.repo.setRequestTaskDone(request, t.id, v),
                        },
                  // Aria peut retirer une tâche tant que l'entrée est active et à venir.
                  onRemove:
                      canCancel &&
                          e.status == EntryStatus.active &&
                          e.isUpcoming(now)
                      ? () => _removeTask(context, hub, e, t)
                      : null,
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

  Future<void> _removeTask(
    BuildContext context,
    DataHub hub,
    AgendaEntry e,
    TaskRef t,
  ) async {
    final last = e is RequestEntry && e.tasks.length == 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retirer cette tâche ?'),
        content: Text(
          last
              ? '« ${t.label} » est la seule tâche de cette demande : '
                    'la demande sera annulée.'
              : '« ${t.label} » sera retirée. Le reste ne change pas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await switch (e) {
      BookingEntry(:final booking) => hub.repo.removeBookingTask(booking, t.id),
      RequestEntry(:final request) => hub.repo.removeRequestTask(request, t.id),
    };
    if (last && context.mounted) Navigator.pop(context);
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

/// Bouton « Effacer » en tête d'une liste : demande confirmation, puis archive.
/// Rien n'est supprimé de la base, et le solde ne change pas.
class ClearListButton extends StatelessWidget {
  const ClearListButton({
    super.key,
    required this.label,
    required this.message,
    required this.onConfirm,
  });

  final String label;
  final String message;
  final Future<void> Function() onConfirm;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OutlinedButton.icon(
          icon: const Icon(Icons.delete_sweep_rounded, size: 20),
          label: Text(label),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('$label ?'),
                content: Text(message),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Non'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Effacer'),
                  ),
                ],
              ),
            );
            if (ok == true) await onConfirm();
          },
        ),
      ),
    );
  }
}

/// Bouton « Effacer l'historique » : archive les réservations et demandes passées ou annulées.
class ClearHistoryButton extends StatelessWidget {
  const ClearHistoryButton({super.key, required this.history});

  final List<AgendaEntry> history;

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    return ClearListButton(
      label: 'Effacer l\'historique',
      message:
          'Les réservations et demandes passées ou annulées ne s\'afficheront '
          'plus, sur vos deux téléphones. Le solde ne change pas.',
      onConfirm: () => hub.repo.archiveEntries(
        bookings: history.whereType<BookingEntry>().map((e) => e.booking),
        requests: history.whereType<RequestEntry>().map((e) => e.request),
      ),
    );
  }
}
