import 'package:material_ui/material_ui.dart';

import '../../data/data_hub.dart';
import '../../data/models.dart';
import '../shared/agenda.dart';
import '../shared/balance_card.dart';
import '../shared/format.dart';
import '../shared/sign_out_button.dart';

/// Tableau de bord du donneur : solde d'Aria, agenda, crédits accordés.
class GiverHome extends StatelessWidget {
  const GiverHome({super.key});

  @override
  Widget build(BuildContext context) {
    final hub = DataScope.of(context);
    final agenda = splitAgenda(hub, DateTime.now());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: const [SignOutButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          BalanceCard(
            title: 'Solde d\'Aria',
            balance: hub.balance,
            granted: hub.granted,
            consumed: hub.consumed,
          ),
          const SizedBox(height: 24),
          Text('À venir', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (agenda.upcoming.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Aucune réservation ni demande à venir.'),
            ),
          for (final e in agenda.upcoming) AgendaTile(entry: e),
          if (agenda.history.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Historique (${agenda.history.length})'),
              children: [for (final e in agenda.history) AgendaTile(entry: e)],
            ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Crédits accordés (${hub.grants.length})'),
            children: [
              for (final g in hub.grants) _GrantTile(grant: g),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Ajouter des crédits'),
        onPressed: () => _addCredits(context, hub),
      ),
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
        SnackBar(content: Text('${formatCredits(halfDays)} ajoutée(s) pour Aria.')),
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
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(g.revoked ? Icons.remove_circle_outline : Icons.add_circle_outline),
      title: Text(
        '+${g.halfDays}${g.note == null ? '' : ' · ${g.note}'}',
        style: g.revoked
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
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
                onPressed: _halfDays > 1 ? () => setState(() => _halfDays--) : null,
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
            _halfDays > 1 ? 'demi-journées (${formatDays(_halfDays)})' : 'demi-journée',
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
