import 'package:material_ui/material_ui.dart';

import 'format.dart';

/// Grande carte qui affiche le solde de crédits.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.title,
    required this.balance,
    this.granted,
    this.consumed,
  });

  final String title;
  final int balance;
  final int? granted;
  final int? consumed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$balance',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    balance > 1 ? 'demi-journées' : 'demi-journée',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (balance > 1)
              Text('soit ${formatDays(balance)}', style: theme.textTheme.bodyMedium),
            if (granted != null && consumed != null) ...[
              const SizedBox(height: 12),
              Text(
                'Accordées : $granted · Utilisées : $consumed',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
