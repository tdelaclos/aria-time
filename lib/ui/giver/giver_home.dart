import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../palette.dart';
import '../shared/agenda.dart';
import '../shared/decor.dart';
import '../shared/format.dart';
import '../../domain/moments.dart';
import '../shared/home_shell.dart';
import '../shared/pause_chips.dart';
import '../shared/month_calendar.dart';

/// Tableau de bord du donneur : solde d'Aria au centre, agenda, historique, crédits accordés,
/// et le bouton « + » pour ajouter des crédits.
class GiverHome extends StatelessWidget {
  const GiverHome({super.key});

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final now = DateTime.now();
    final agenda = splitAgenda(hub, now);
    final grants = hub.grants.where((g) => !g.archived).toList();
    final pauses = pausesOf(hub, now);

    return HomeShell(
      name: hub.me.name,
      greeting: greetingFor(momentOf(now)),
      subtitle: pauses.today != null
          ? 'Aujourd\'hui, c\'est le temps d\'Aria.'
          : 'Le temps que tu offres à Aria.',
      celebrate: pauses.today != null,
      hero: CreditBlob(
        label: 'Solde d\'Aria',
        balance: hub.balance,
        footer: Column(
          children: [
            BlobChip(
              child: Text(
                'Accordées : ${hub.granted} · Utilisées : ${hub.consumed}',
              ),
            ),
            if (pauses.today != null) ...[
              const SizedBox(height: 10),
              PauseTodayChip(booking: pauses.today!),
            ] else if (pauses.next != null) ...[
              const SizedBox(height: 10),
              CountdownChip(booking: pauses.next!, prefix: 'Pause d\'Aria'),
            ],
          ],
        ),
      ),
      onAction: () => _addCredits(context, hub),
      tabs: [
        HomeTab(
          item: const NavItem(Icons.dashboard_rounded, 'Accueil'),
          build: (_) => [
            SectionTitle(
              'À venir',
              trailing: agenda.upcoming.isEmpty
                  ? null
                  : '${agenda.upcoming.length}',
            ),
            if (agenda.upcoming.isEmpty)
              const EmptyState(
                icon: Icons.event_available_rounded,
                text: 'Aucune réservation ni demande à venir.',
              ),
            for (final e in agenda.upcoming) AgendaTile(entry: e),
          ],
        ),
        HomeTab(
          item: const NavItem(Icons.calendar_month_rounded, 'Calendrier'),
          title: 'Calendrier',
          build: (_) => [const MonthCalendar()],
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
            for (final e in agenda.history) AgendaTile(entry: e),
          ],
        ),
        HomeTab(
          item: const NavItem(Icons.redeem_rounded, 'Crédits'),
          title: 'Crédits accordés',
          build: (_) => [
            if (grants.isNotEmpty)
              ClearListButton(
                label: 'Effacer la liste',
                message:
                    'Ces lignes ne s\'afficheront plus. Les crédits restent '
                    'acquis : le solde d\'Aria ne change pas.',
                onConfirm: () => hub.repo.archiveGrants(grants),
              ),
            if (grants.isEmpty)
              const EmptyState(
                icon: Icons.redeem_rounded,
                text: 'Appuie sur + pour offrir du temps à Aria.',
              ),
            for (final g in grants) _GrantTile(grant: g),
          ],
        ),
      ],
    );
  }

  Future<void> _addCredits(BuildContext context, DataHub hub) async {
    final result = await showDialog<(int, String)>(
      context: context,
      builder: (_) => const _GrantDialog(),
    );
    if (result == null) return;
    final (halfDays, note) = result;
    await hub.repo.addGrant(halfDays, note: note);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${formatCredits(halfDays)} ajoutée(s) pour Aria.'),
        ),
      );
    }
  }
}

class _GrantTile extends StatelessWidget {
  const _GrantTile({required this.grant});

  final Grant grant;

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final g = grant;
    final date = g.createdAt == null ? '' : formatDateTime(g.createdAt!);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
        leading: IconTile(
          icon: g.revoked ? Icons.remove_rounded : Icons.add_rounded,
          warm: !g.revoked,
        ),
        title: Text(
          '+${g.halfDays}${g.note == null ? '' : ' · ${g.note}'}',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: context.palette.ink,
            decoration: g.revoked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(g.revoked ? '$date · retiré' : date),
        trailing: g.revoked
            ? null
            : IconButton(
                tooltip: 'Retirer cet ajout',
                icon: const Icon(Icons.undo),
                // Interdit si le solde deviendrait négatif.
                onPressed: hub.balance - g.halfDays < 0
                    ? null
                    : () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Retirer cet ajout ?'),
                            content: Text(
                              'Le solde d\'Aria baissera de ${formatCredits(g.halfDays)}.',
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
                        if (ok == true) await hub.repo.revokeGrant(g);
                      },
              ),
      ),
    );
  }
}

/// Saisie du nombre de demi-journées à ajouter et d'une note.
class _GrantDialog extends StatefulWidget {
  const _GrantDialog();

  @override
  State<_GrantDialog> createState() => _GrantDialogState();
}

class _GrantDialogState extends State<_GrantDialog> {
  int _halfDays = 2;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Ajouter des crédits'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                icon: const Icon(Icons.remove),
                onPressed: _halfDays > 1
                    ? () => setState(() => _halfDays--)
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('$_halfDays', style: theme.textTheme.displaySmall),
              ),
              IconButton.filledTonal(
                icon: const Icon(Icons.add),
                onPressed: () => setState(() => _halfDays++),
              ),
            ],
          ),
          Text(
            _halfDays > 1
                ? 'demi-journées (${formatDays(_halfDays)})'
                : 'demi-journée',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note (facultatif)',
              hintText: 'Ex. : congés de Noël',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (_halfDays, _note.text)),
          child: const Text('Ajouter'),
        ),
      ],
    );
  }
}
