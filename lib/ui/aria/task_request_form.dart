import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../../domain/booking_rules.dart';
import '../palette.dart';
import '../shared/confirmation_screen.dart';
import '../shared/day_picker.dart';
import '../shared/decor.dart';
import '../shared/format.dart';
import '../shared/task_picker.dart';

/// Écran d'Aria : demander des tâches un jour non réservé, sans dépenser de crédit.
class TaskRequestForm extends StatefulWidget {
  const TaskRequestForm({super.key});

  @override
  State<TaskRequestForm> createState() => _TaskRequestFormState();
}

class _TaskRequestFormState extends State<TaskRequestForm> {
  DateTime? _day;
  List<TaskItem> _tasks = [];
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final occupied = hub.occupied;
    bool isFree(DateTime d) => !occupied.any((p) => p.touchesDay(d));

    _day ??= firstAllowedDay(today(), isFree);
    final day = _day;
    final error = day == null
        ? 'Aucun jour libre dans l\'année.'
        : validateTaskRequest(
            day: day,
            taskCount: _tasks.length,
            occupied: occupied,
            now: DateTime.now(),
          );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Demander des tâches')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.palette.sandPale,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const IconTile(
                  icon: Icons.volunteer_activism_rounded,
                  warm: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Pour un jour non réservé.\nÇa ne coûte aucun crédit.',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: context.palette.warmText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          FormSection(
            title: 'Quel jour ?',
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(day == null ? 'Choisir' : formatDayLong(day)),
                onPressed: () async {
                  final d = await pickDay(
                    context,
                    initial: day ?? today(),
                    allowed: isFree,
                  );
                  if (d != null) setState(() => _day = d);
                },
              ),
            ),
          ),
          FormSection(
            title: 'Quelles tâches ?',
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
          if (error != null && _tasks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                error,
                style: TextStyle(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const SizedBox(height: 8),
          WarmButton(
            label: 'Envoyer',
            icon: Icons.send_rounded,
            busy: _saving,
            onPressed: (day == null || error != null)
                ? null
                : () => _submit(hub, day),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(DataHub hub, DateTime day) async {
    setState(() => _saving = true);
    try {
      await hub.repo.createTaskRequest(day, _tasks, note: _note.text);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ConfirmationScreen(
            title: 'Demande envoyée !',
            subtitle: formatDayLong(day),
            lines: [
              const ConfirmationLine(
                Icons.volunteer_activism_rounded,
                'Sans crédit',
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Échec de l\'envoi : $e')));
    }
  }
}
