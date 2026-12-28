import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/money_format.dart';
import '../../core/format/share_format.dart';
import 'spendable_section.dart';

class BudgetOverviewCard extends StatelessWidget {
  const BudgetOverviewCard({
    required this.summary,
    required this.onOpenPlanning,
    super.key,
  });

  final MonthlySummary summary;
  final VoidCallback onOpenPlanning;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final muted = textTheme.bodySmall?.copyWith(color: palette.textSecondary);
    final budget = summary.budget;
    final spent = formatBrl(summary.totalCents);
    if (budget == null) {
      return SpendlyCard(
        title: 'Teto de gastos',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              spent,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text('gastos no mês', style: muted),
            const SizedBox(height: SpendlySpacing.sm),
            Text(
              'Cadastre as receitas do mês para ver quanto já foi usado do teto '
              'de gastos (necessidades e desejos do 50/30/20).',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            TextButton(
              onPressed: onOpenPlanning,
              child: const Text('Ver planejamento'),
            ),
          ],
        ),
      );
    }
    final exceeded = budget.balanceCents < 0;
    final color = exceeded ? palette.danger : palette.success;
    final used = formatShare(budget.usedBasisPoints);
    final remaining = exceeded
        ? 'Passou ${formatBrl(-budget.balanceCents)} do teto'
        : '${formatBrl(budget.balanceCents)} restantes';
    final spendable = summary.spendable;
    final monthBalance = summary.availableBalanceCents;
    final status = exceeded ? 'Acima do teto' : 'Controlado';
    return Semantics(
      label:
          'Teto de gastos, $status: $spent de ${formatBrl(budget.amountCents)} '
          'de teto, $used do teto, $remaining'
          '${spendable != null
              ? ', posso gastar ${formatBrl(spendable.spendableCents)}'
              : monthBalance == null
              ? ''
              : ', ${_monthBalanceText(monthBalance)}'}',
      excludeSemantics: true,
      child: SpendlyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'TETO DE GASTOS',
                    style: textTheme.labelMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SpendlySpacing.md,
                      vertical: SpendlySpacing.xs,
                    ),
                    child: Text(
                      status,
                      style: textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SpendlySpacing.sm),
            Text(
              spent,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'gastos · teto de ${formatBrl(budget.amountCents)}',
              style: muted,
            ),
            const SizedBox(height: SpendlySpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: budget.usedBasisPoints.clamp(0, 10000) / 10000,
                minHeight: 8,
                color: exceeded ? palette.danger : palette.primary,
                backgroundColor: palette.accentSurface,
              ),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Row(
              children: [
                Expanded(child: Text('$used do teto', style: muted)),
                Text(
                  remaining,
                  style: textTheme.bodySmall?.copyWith(
                    color: exceeded ? palette.danger : palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text('Teto = necessidades + desejos do planejamento', style: muted),
            if (spendable != null) ...[
              const Divider(height: SpendlySpacing.xl),
              SpendableSection(spendable: spendable),
            ] else if (summary.spendableSetupPending) ...[
              const Divider(height: SpendlySpacing.xl),
              const SpendableSetupPrompt(),
            ] else if (monthBalance != null) ...[
              const Divider(height: SpendlySpacing.xl),
              _MonthBalance(
                balanceCents: monthBalance,
                transfersCents: summary.transfersCents,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _monthBalanceText(int balanceCents) => balanceCents < 0
    ? 'Faltaram ${formatBrl(-balanceCents)} para fechar o mês'
    : 'Sobraram ${formatBrl(balanceCents)} no mês';

String _balanceFormula(int transfersCents) {
  if (transfersCents == 0) return 'receitas − despesas';
  final sign = transfersCents > 0 ? '−' : '+';
  final word = transfersCents > 0 ? 'guardados' : 'retirados';
  return 'receitas − despesas $sign ${formatBrl(transfersCents.abs())} '
      '$word em metas';
}

class _MonthBalance extends StatelessWidget {
  const _MonthBalance({
    required this.balanceCents,
    required this.transfersCents,
  });

  final int balanceCents;
  final int transfersCents;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final muted = textTheme.bodySmall?.copyWith(color: palette.textSecondary);
    final color = balanceCents < 0 ? palette.danger : palette.success;
    final value = balanceCents < 0
        ? '−${formatBrl(-balanceCents)}'
        : formatBrl(balanceCents);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saldo do mês', style: textTheme.bodyMedium),
                  Text(_balanceFormula(transfersCents), style: muted),
                ],
              ),
            ),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: SpendlySpacing.xs),
        Text(_monthBalanceText(balanceCents), style: muted),
      ],
    );
  }
}

class IncomeExpenseRow extends StatelessWidget {
  const IncomeExpenseRow({required this.summary, super.key});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final income = summary.incomeCents;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _FigureCard(
              label: 'RECEITAS',
              value: income == null ? '—' : formatBrl(income),
              color: context.palette.success,
              hint: income == null ? 'Controle de receitas desligado' : null,
            ),
          ),
          const SizedBox(width: SpendlySpacing.md),
          Expanded(
            child: _FigureCard(
              label: 'DESPESAS',
              value: formatBrl(summary.totalCents),
              color: context.palette.danger,
            ),
          ),
        ],
      ),
    );
  }
}

class _FigureCard extends StatelessWidget {
  const _FigureCard({
    required this.label,
    required this.value,
    required this.color,
    this.hint,
  });

  final String label;
  final String value;
  final Color color;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.palette.textSecondary;
    return Semantics(
      label: '$label: $value${hint == null ? '' : ', $hint'}',
      excludeSemantics: true,
      child: SpendlyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: textTheme.labelMedium?.copyWith(color: muted)),
            const SizedBox(height: SpendlySpacing.sm),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (hint != null)
              Text(hint!, style: textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ),
      ),
    );
  }
}
