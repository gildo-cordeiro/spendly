import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../expenses/expense_details_sheet.dart' show DetailRow;

class IncomeDetailsSheet extends StatelessWidget {
  const IncomeDetailsSheet({
    required this.income,
    required this.onEdit,
    required this.onDelete,
    this.categoryName,
    super.key,
  });

  final Income income;
  final String? categoryName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String get _recurrence {
    if (!income.recurring) {
      return 'Não';
    }
    final until = ReferenceMonth.tryParse(income.recurringUntil);
    return until == null
        ? 'Todo mês'
        : 'Todo mês, até ${until.month.toString().padLeft(2, '0')}/${until.year}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reference = ReferenceMonth.tryParse(income.referenceMonth);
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
              child: Text(income.description, style: textTheme.titleLarge),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              '+ ${formatBrl(income.amountCents)}',
              style: textTheme.titleMedium?.copyWith(
                color: context.palette.success,
              ),
            ),
            const SizedBox(height: SpendlySpacing.lg),
            if (categoryName case final name?) DetailRow('Categoria', name),
            DetailRow('Data', formatDate(income.date)),
            if (reference != null)
              DetailRow('Mês de referência', reference.label),
            DetailRow('Receita fixa', _recurrence),
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: 'Editar',
              icon: Icons.edit_outlined,
              expand: true,
              onPressed: onEdit,
            ),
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
