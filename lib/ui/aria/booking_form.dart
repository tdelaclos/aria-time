import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../../domain/booking_rules.dart';
import '../../domain/french_calendar.dart';
import '../../domain/half_day.dart';
import '../palette.dart';
import '../shared/confirmation_screen.dart';
import '../shared/day_picker.dart';
import '../shared/decor.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Réserver du temps')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          FormSection(
            title: 'Quand ?',
            child: Column(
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
                const SizedBox(height: 14),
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
              ],
            ),
          ),
          if (period != null)
            _CostSummary(period: period, balance: hub.balance, error: error),
          FormSection(
            title: 'Tâches à me déléguer',
            child: TaskPicker(
              selected: _tasks,
              onChanged: (t) => setState(() => _tasks = t),
            ),
          ),
          FormSection(
            title: 'Un petit mot ?',
            child: TextField(
              controller: _note,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Facultatif'),
            ),
          ),
          const SizedBox(height: 8),
          WarmButton(
            label: 'Réserver',
            icon: Icons.check_rounded,
            busy: _saving,
            onPressed: (period == null || error != null)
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
      final remaining = hub.balance - period.cost;
      await hub.repo.createBooking(period, _tasks, note: _note.text);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ConfirmationScreen(
            title: 'C\'est réservé !',
            subtitle: formatPeriod(period),
            lines: [
              ConfirmationLine(
                Icons.hourglass_bottom_rounded,
                '${formatCredits(period.cost)} utilisée(s)',
              ),
              ConfirmationLine(
                Icons.savings_rounded,
                remaining > 0
                    ? 'Il te reste ${formatCredits(remaining)}'
                    : 'Tu as utilisé tout ton temps disponible',
              ),
              ConfirmationLine(
                Icons.notifications_active_rounded,
                'Notification envoyée à ${hub.partnerName}',
              ),
            ],
            tasks: [for (final t in _tasks) t.display],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Échec de la réservation : $e')));
    }
  }
}

/// Récapitulatif : la période, son coût, et le solde restant (ou l'erreur).
class _CostSummary extends StatelessWidget {
  const _CostSummary({
    required this.period,
    required this.balance,
    required this.error,
  });

  final Period period;
  final int balance;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final ok = error == null;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: ok ? context.palette.heroGradient : null,
        color: ok ? null : context.palette.sandPale,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: ok
                  ? Colors.white.withValues(alpha: 0.16)
                  : context.palette.card,
              borderRadius: BorderRadius.circular(22),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${period.cost}',
                  style: display(
                    28,
                    color: ok ? Colors.white : context.palette.terracotta,
                  ),
                ),
                Text(
                  period.cost > 1 ? 'crédits' : 'crédit',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: ok ? Colors.white70 : context.palette.terracotta,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatPeriod(period),
                  style: display(
                    18,
                    color: ok ? Colors.white : context.palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ok
                      ? 'Il te restera ${formatCredits(balance - period.cost)}.'
                      : error!,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ok
                        ? Colors.white.withValues(alpha: 0.85)
                        : context.palette.warmText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
