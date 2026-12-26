import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import 'goal_labels.dart';

sealed class GoalYieldChoice {
  const GoalYieldChoice();
}

final class GoalYieldAdjust extends GoalYieldChoice {
  const GoalYieldAdjust();
}

final class GoalYieldPercent extends GoalYieldChoice {
  const GoalYieldPercent(this.percent);

  final int percent;
}

class GoalYieldSheet extends StatefulWidget {
  const GoalYieldSheet({required this.goal, super.key});

  final Goal goal;

  static Future<GoalYieldChoice?> show(BuildContext context, Goal goal) {
    return showModalBottomSheet<GoalYieldChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(child: GoalYieldSheet(goal: goal)),
    );
  }

  @override
  State<GoalYieldSheet> createState() => _GoalYieldSheetState();
}

class _GoalYieldSheetState extends State<GoalYieldSheet> {
  late final TextEditingController _percent = TextEditingController(
    text: '${widget.goal.cdiPercent ?? 100}',
  );

  @override
  void dispose() {
    _percent.dispose();
    super.dispose();
  }

  int? get _parsed {
    final value = int.tryParse(_percent.text.trim());
    return value != null && value >= 1 && value <= 200 ? value : null;
  }

  @override
  Widget build(BuildContext context) {
    final estimate = widget.goal.yieldEstimate;
    if (estimate == null) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;
    final parsed = _parsed;
    final changed = parsed != null && parsed != widget.goal.cdiPercent;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + SpendlySpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Rendimento da reserva', style: textTheme.titleMedium),
          Text(
            'Estimativa a ${estimate.cdiPercent}% do CDI',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: SpendlySpacing.md),
          _Row('Rendimento bruto', formatBrl(estimate.grossCents)),
          if (estimate.iofCents > 0)
            _Row('IOF', '− ${formatBrl(estimate.iofCents)}'),
          _Row('Imposto de renda', '− ${formatBrl(estimate.irCents)}'),
          _Row(
            'Rendimento líquido',
            formatBrl(estimate.netCents),
            color: context.palette.success,
          ),
          _Row(
            'CDI',
            '${annualRateLabel(estimate.cdiAnnualBasisPoints)} '
                '(até ${formatDate(estimate.ratesUpTo)})',
          ),
          const SizedBox(height: SpendlySpacing.md),
          SpendlyTextField(
            label: 'Quanto do CDI a caixinha rende (%)',
            controller: _percent,
            keyboardType: TextInputType.number,
            errorText: parsed == null ? 'Informe de 1 a 200.' : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Text(
            'É só uma estimativa e não entra no saldo do mês. Para igualar '
            'ao banco, ajuste ao saldo real.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: SpendlySpacing.md),
          if (changed)
            SpendlyButton(
              label: 'Salvar',
              expand: true,
              onPressed: () =>
                  Navigator.of(context).pop(GoalYieldPercent(parsed)),
            ),
          const SizedBox(height: SpendlySpacing.sm),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(const GoalYieldAdjust()),
            child: const Text('Ajustar ao saldo real'),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodyMedium),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class GoalYieldAdjustment {
  const GoalYieldAdjustment(this.balanceCents, this.date);

  final int balanceCents;
  final Date date;
}

class GoalAdjustSheet extends StatefulWidget {
  const GoalAdjustSheet({required this.goal, this.checking, super.key});

  final Goal goal;
  final GoalContribution? checking;

  static Future<GoalYieldAdjustment?> show(
    BuildContext context,
    Goal goal, {
    GoalContribution? checking,
  }) {
    return showModalBottomSheet<GoalYieldAdjustment>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: GoalAdjustSheet(goal: goal, checking: checking),
      ),
    );
  }

  @override
  State<GoalAdjustSheet> createState() => _GoalAdjustSheetState();
}

class _GoalAdjustSheetState extends State<GoalAdjustSheet> {
  int? _cents;
  Date _date = DateTime.now().toDate();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Data do ajuste',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked.toDate());
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cents = _cents;
    final difference = cents == null ? null : cents - widget.goal.savedCents;
    final checking = widget.checking;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + SpendlySpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            checking == null
                ? 'Ajustar ao saldo real'
                : 'Conferir rendimento de ${monthNameLabel(checking.date.month)}',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: SpendlySpacing.xs),
          Text(
            'Veja o saldo da caixinha no app do banco e informe aqui.',
            style: textTheme.bodySmall,
          ),
          if (checking != null) ...[
            const SizedBox(height: SpendlySpacing.md),
            _Row(
              'Rendimento lançado',
              '+ ${formatBrl(checking.amountCents)}',
              color: context.palette.success,
            ),
          ],
          const SizedBox(height: SpendlySpacing.md),
          MoneyField(
            label: 'Saldo no banco hoje',
            onChanged: (value) => setState(() => _cents = value),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event_outlined),
            label: Text('Data: ${formatDate(_date)}'),
          ),
          const SizedBox(height: SpendlySpacing.md),
          _Row('Guardado registrado', formatBrl(widget.goal.savedCents)),
          if (difference != null)
            _Row(
              'Rendimento real',
              '${difference >= 0 ? '+' : '−'} '
                  '${formatBrl(difference.abs())}',
              color: difference >= 0
                  ? context.palette.success
                  : context.palette.danger,
            ),
          const SizedBox(height: SpendlySpacing.sm),
          Text(switch (difference) {
            0 =>
              'O saldo informado é igual ao guardado; não há o que '
                  'ajustar.',
            final int value when value < 0 =>
              'A reserva diminui e o saldo do mês não muda.',
            _ =>
              'Lança o rendimento como receita e guarda o mesmo valor '
                  'na reserva. O saldo do mês não muda.',
          }, style: textTheme.bodySmall),
          const SizedBox(height: SpendlySpacing.md),
          SpendlyButton(
            label: checking == null
                ? 'Confirmar ajuste'
                : 'Corrigir para o saldo do banco',
            expand: true,
            onPressed: cents == null || difference == 0
                ? null
                : () =>
                      Navigator.of(context)
                          .pop(GoalYieldAdjustment(cents, _date)),
          ),
          if (checking != null) ...[
            const SizedBox(height: SpendlySpacing.sm),
            SpendlyButton.secondary(
              label: 'Está certo',
              expand: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ],
      ),
    );
  }
}
