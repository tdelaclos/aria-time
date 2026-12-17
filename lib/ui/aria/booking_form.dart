import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../../domain/booking_rules.dart';
import '../../domain/french_calendar.dart';
import '../../domain/half_day.dart';
import '../shared/day_picker.dart';
import '../shared/format.dart';
import '../shared/task_picker.dart';

/// Écran d'Aria : réserver une période avec ses crédits.
class BookingForm extends StatefulWidget {
  const BookingForm({super.key});

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  DateTime? _startDay;
  Half _startHalf = Half.am;
  DateTime? _endDay;
  Half _endHalf = Half.pm;
  List<TaskItem> _tasks = [];
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Par défaut : du prochain créneau encore réservable jusqu'à la fin de ce jour-là.
    final first = firstBookableSlot(DateTime.now());
    _startDay = first.date;
    _startHalf = first.half;
    _endDay = first.date;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Period? get _period => (_startDay == null || _endDay == null)
      ? null
      : Period(Slot(_startDay!, _startHalf), Slot(_endDay!, _endHalf));

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final period = _period;
    final error = period == null
        ? null
        : validateBooking(
            period: period,
            currentBalance: hub.balance,
            occupied: hub.occupied,
            now: DateTime.now(),
          );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Réserver du temps')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SlotField(
            label: 'Début',
            day: _startDay,
            half: _startHalf,
            onHalf: (h) => setState(() => _startHalf = h),
            onPickDay: () async {
              final d = await pickDay(
                context,
                initial: _startDay ?? today(),
                allowed: isWorkingDay,
              );
              if (d == null) return;
              setState(() {
                _startDay = d;
                if (_endDay == null || _endDay!.isBefore(d)) _endDay = d;
              });
            },
          ),
          const SizedBox(height: 16),
          SlotField(
            label: 'Fin',
            day: _endDay,
            half: _endHalf,
            onHalf: (h) => setState(() => _endHalf = h),
            onPickDay: () async {
              final first = _startDay ?? today();
              final d = await pickDay(
                context,
                initial: _endDay ?? first,
                first: first,
                allowed: isWorkingDay,
              );
              if (d != null) setState(() => _endDay = d);
            },
          ),
          const SizedBox(height: 20),
          if (period != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.hourglass_bottom),
                title: Text(formatPeriod(period)),
                subtitle: Text(
                  'Coût : ${formatCredits(period.cost)}\n'
                  'Solde après réservation : ${hub.balance - period.cost}',
                ),
                isThreeLine: true,
              ),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ),
          const SizedBox(height: 20),
          Text('Tâches à déléguer (facultatif)', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          TaskPicker(
            selected: _tasks,
            onChanged: (t) => setState(() => _tasks = t),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _note,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Un mot (facultatif)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('Réserver'),
            onPressed: (period == null || error != null || _saving)
                ? null
                : () => _submit(hub, period),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(DataHub hub, Period period) async {
    setState(() => _saving = true);
    try {
      await hub.repo.createBooking(period, _tasks, note: _note.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('C\'est réservé !')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Échec de la réservation : $e')),
      );
    }
  }
}
