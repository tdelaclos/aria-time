import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../../domain/booking_rules.dart';
import '../shared/day_picker.dart';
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
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Pour un jour non réservé. Ça ne coûte aucun crédit.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Text('Jour', style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today, size: 18),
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
          const SizedBox(height: 20),
          Text('Tâches', style: theme.textTheme.titleSmall),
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
          if (error != null && _tasks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.send),
            label: const Text('Envoyer'),
            onPressed: (day == null || error != null || _saving)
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demande envoyée !')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Échec de l\'envoi : $e')),
      );
    }
  }
}
