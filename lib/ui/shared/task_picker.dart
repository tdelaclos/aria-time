import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';

/// Sélection de tâches dans le catalogue, avec création d'une nouvelle tâche à la volée.
class TaskPicker extends StatelessWidget {
  const TaskPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final List<TaskItem> selected;
  final ValueChanged<List<TaskItem>> onChanged;

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final selectedIds = selected.map((t) => t.id).toSet();
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final task in hub.tasks)
          FilterChip(
            label: Text(task.display),
            selected: selectedIds.contains(task.id),
            onSelected: (on) {
              HapticFeedback.selectionClick();
              onChanged(
                on
                    ? [...selected, task]
                    : selected.where((t) => t.id != task.id).toList(),
              );
            },
          ),
        ActionChip(
          avatar: const Icon(Icons.add, size: 18),
          label: const Text('Nouvelle tâche'),
          onPressed: () async {
            final label = await _askLabel(context);
            if (label == null) return;
            final task = await hub.repo.createTask(label);
            onChanged([...selected, task]);
          },
        ),
      ],
    );
  }

  Future<String?> _askLabel(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle tâche'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ex. : Sortir le chien'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    ).then((v) => (v == null || v.trim().isEmpty) ? null : v.trim());
  }
}
