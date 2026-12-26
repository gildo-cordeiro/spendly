import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/money_format.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    required this.toReview,
    required this.dueToday,
    required this.onOpenReview,
    required this.onOpenExpense,
    super.key,
  });

  final int toReview;
  final List<MonthlyExpense> dueToday;
  final VoidCallback onOpenReview;
  final void Function(Expense expense) onOpenExpense;

  @override
  Widget build(BuildContext context) {
    final empty = toReview == 0 && dueToday.isEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: SafeArea(
        top: false,
        child: empty
            ? const EmptyState(
                icon: Icons.notifications_none,
                message: 'Nada novo por aqui.',
              )
            : ListView(
                padding: const EdgeInsets.all(SpendlySpacing.lg),
                children: [
                  if (toReview > 0)
                    _NotificationTile(
                      icon: Icons.fact_check_outlined,
                      title: 'Para revisar',
                      subtitle: toReview == 1
                          ? '1 compra lida das notificações do banco'
                          : '$toReview compras lidas das notificações do banco',
                      onTap: onOpenReview,
                    ),
                  for (final item in dueToday)
                    _NotificationTile(
                      icon: Icons.event_outlined,
                      title: 'Vence hoje: ${item.expense.description}',
                      subtitle: formatBrl(item.installment.amountCents),
                      onTap: () => onOpenExpense(item.expense),
                    ),
                ],
              ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
      child: SpendlyCard(
        onTap: onTap,
        padding: const EdgeInsets.all(SpendlySpacing.md),
        child: Row(
          children: [
            Icon(icon, color: context.palette.primary),
            const SizedBox(width: SpendlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
