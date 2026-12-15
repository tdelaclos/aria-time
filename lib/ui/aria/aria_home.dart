import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../shared/agenda.dart';
import '../shared/balance_card.dart';
import '../shared/sign_out_button.dart';
import 'booking_form.dart';
import 'task_request_form.dart';

/// Accueil d'Aria : son solde, ses réservations et demandes, et les deux actions.
class AriaHome extends StatelessWidget {
  const AriaHome({super.key});

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final agenda = splitAgenda(hub, DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour ${hub.me.name}'.trim()),
        actions: const [SignOutButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          BalanceCard(title: 'Ton temps disponible', balance: hub.balance),
          const SizedBox(height: 24),
          Text('À venir', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (agenda.upcoming.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Rien de prévu pour l\'instant.'),
            ),
          for (final e in agenda.upcoming) AgendaTile(entry: e, canCancel: true),
          if (agenda.history.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Historique (${agenda.history.length})'),
              children: [
                for (final e in agenda.history) AgendaTile(entry: e, canCancel: true),
              ],
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.event_available),
                  label: const Text('Réserver'),
                  onPressed: hub.balance > 0
                      ? () => pushWithHub<void>(context, const BookingForm())
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.checklist),
                  label: const Text('Tâches'),
                  onPressed: () => pushWithHub<void>(context, const TaskRequestForm()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
