import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../palette.dart';
import '../shared/agenda.dart';
import '../shared/decor.dart';
import '../../domain/moments.dart';
import '../shared/format.dart';
import '../shared/home_shell.dart';
import '../shared/month_calendar.dart';
import '../shared/pause_chips.dart';
import 'booking_form.dart';
import 'task_request_form.dart';

/// Accueil d'Aria : son solde au centre, ce qui est prévu, l'historique,
/// et le bouton « + » pour réserver ou demander des tâches.
class AriaHome extends StatelessWidget {
  const AriaHome({super.key});

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final now = DateTime.now();
    final agenda = splitAgenda(hub, now);
    final pauses = pausesOf(hub, now);
    final moment = momentOf(now);

    return HomeShell(
      name: hub.me.name,
      greeting: greetingFor(moment),
      subtitle: pauses.today != null
          ? 'C\'est ton jour, profite !'
          : ariaSubtitleFor(moment),
      celebrate: pauses.today != null,
      hero: CreditBlob(
        label: 'Ton temps disponible',
        balance: hub.balance,
        footer: pauses.today != null
            ? PauseTodayChip(booking: pauses.today!)
            : pauses.next != null
            ? CountdownChip(booking: pauses.next!)
            : null,
      ),
      onAction: () => _showActions(context, hub),
      tabs: [
        HomeTab(
          item: const NavItem(Icons.home_rounded, 'Accueil'),
          build: (_) => [
            SectionTitle(
              'À venir',
              trailing: agenda.upcoming.isEmpty
                  ? null
                  : '${agenda.upcoming.length}',
            ),
            if (agenda.upcoming.isEmpty)
              const EmptyState(
                icon: Icons.spa_rounded,
                text: 'Rien de prévu pour l\'instant.\nAppuie sur + pour réserver du temps.',
              ),
            for (final e in agenda.upcoming)
              AgendaTile(entry: e, canCancel: true),
          ],
        ),
        HomeTab(
          item: const NavItem(Icons.calendar_month_rounded, 'Calendrier'),
          title: 'Calendrier',
          build: (_) => [const MonthCalendar(canCancel: true)],
        ),
        HomeTab(
          item: const NavItem(Icons.history_rounded, 'Historique'),
          title: 'Historique',
          build: (_) => [
            if (agenda.history.isNotEmpty)
              ClearHistoryButton(history: agenda.history),
            if (agenda.history.isEmpty)
              const EmptyState(
                icon: Icons.history_rounded,
                text: 'Pas encore d\'historique.',
              ),
            for (final e in agenda.history)
              AgendaTile(entry: e, canCancel: true),
          ],
        ),
      ],
    );
  }

  void _showActions(BuildContext context, DataHub hub) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Que veux-tu faire ?',
                style: display(24, color: context.palette.forest),
              ),
              const SizedBox(height: 16),
              _ActionCard(
                icon: Icons.event_available_rounded,
                title: 'Réserver du temps',
                subtitle: hub.balance > 0
                    ? 'Avec tes crédits · ${formatCredits(hub.balance)} disponible(s)'
                    : 'Plus de crédit disponible pour l\'instant',
                onTap: hub.balance > 0
                    ? () {
                        Navigator.pop(sheetContext);
                        pushWithHub<void>(context, const BookingForm());
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              _ActionCard(
                icon: Icons.checklist_rounded,
                warm: true,
                title: 'Demander des tâches',
                subtitle: 'Un jour non réservé, sans crédit',
                onTap: () {
                  Navigator.pop(sheetContext);
                  pushWithHub<void>(context, const TaskRequestForm());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.warm = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Material(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                IconTile(icon: icon, warm: warm, size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: display(19, color: context.palette.forest),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: context.palette.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: context.palette.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
