import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../cards/card_labels.dart';
import 'expense_labels.dart';

class ExpenseDetailsSheet extends StatelessWidget {
  const ExpenseDetailsSheet({
    required this.expense,
    required this.onEdit,
    required this.onDelete,
    this.moveLabel,
    this.onMove,
    super.key,
  });

  final Expense expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String? moveLabel;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = expense.installmentCount;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SpendlySpacing.xl,
          0,
          SpendlySpacing.xl,
          SpendlySpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(expense.description, style: textTheme.titleLarge),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              count == 1
                  ? '${formatBrl(expense.amountCents)} à vista'
                  : '${formatBrl(expense.amountCents)} em ${count}x',
              style: textTheme.titleMedium?.copyWith(
                color: context.palette.primary,
              ),
            ),
            const SizedBox(height: SpendlySpacing.lg),
            DetailRow('Categoria', expense.category.name),
            DetailRow(
              'Forma de pagamento',
              paymentMethodLabels[expense.paymentMethod.name] ??
                  expense.paymentMethod.name,
            ),
            if (expense.card case final card?)
              DetailRow(
                'Cartão',
                cardLabel(card),
                leadingColor: cardColor(card.color),
              ),
            DetailRow('Data da compra', formatDate(expense.date)),
            DetailRow('Registrada por', expense.registeredBy.name),
            if (expense.note case final note?) ...[
              const SizedBox(height: SpendlySpacing.md),
              Container(
                padding: const EdgeInsets.all(SpendlySpacing.md),
                decoration: BoxDecoration(
                  color: context.palette.accentSurface,
                  borderRadius: BorderRadius.circular(SpendlySpacing.radiusMd),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Observação',
                      style: textTheme.labelMedium?.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: SpendlySpacing.xs),
                    Text(note, style: textTheme.bodyLarge),
                  ],
                ),
              ),
            ],
            if (count > 1) ...[
              const SizedBox(height: SpendlySpacing.lg),
              Text('Parcelas', style: textTheme.titleMedium),
              const SizedBox(height: SpendlySpacing.sm),
              for (final installment in expense.installments)
                _InstallmentRow(installment: installment, count: count),
            ],
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: 'Editar',
              icon: Icons.edit_outlined,
              expand: true,
              onPressed: onEdit,
            ),
            if (moveLabel != null && onMove != null) ...[
              const SizedBox(height: SpendlySpacing.sm),
              SpendlyButton.secondary(
                label: moveLabel!,
                icon: Icons.swap_horiz,
                expand: true,
                onPressed: onMove,
              ),
            ],
            const SizedBox(height: SpendlySpacing.sm),
            SpendlyButton.secondary(
              label: 'Excluir',
              icon: Icons.delete_outline,
              expand: true,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {this.leadingColor, super.key});

  final String label;
  final String value;
  final Color? leadingColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: context.palette.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: SpendlySpacing.md),
          if (leadingColor case final color?) ...[
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 12),
              ),
            ),
            const SizedBox(width: SpendlySpacing.sm),
          ],
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _InstallmentRow extends StatelessWidget {
  const _InstallmentRow({required this.installment, required this.count});

  final Installment installment;
  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final paid = installment.paid;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${installment.number}/$count · ${formatDate(installment.dueDate)}',
              style: textTheme.bodyMedium,
            ),
          ),
          Text(formatBrl(installment.amountCents), style: textTheme.bodyMedium),
          const SizedBox(width: SpendlySpacing.sm),
          Icon(
            paid ? Icons.check_circle : Icons.schedule,
            size: 18,
            color: paid
                ? context.palette.success
                : context.palette.textSecondary,
            semanticLabel: paid ? 'Paga' : 'Pendente',
          ),
        ],
      ),
    );
  }
}
