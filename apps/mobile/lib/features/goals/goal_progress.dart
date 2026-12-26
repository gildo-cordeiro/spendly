import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/theme/spendly_palette.dart';
import '../../app/theme/spendly_spacing.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import 'goal_labels.dart';

class GoalProgress extends StatelessWidget {
  const GoalProgress({required this.goal, this.onYieldDetails, super.key});

  final Goal goal;
  final VoidCallback? onYieldDetails;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percent = goalPercent(goal);
    final deadline = goal.deadline;
    final status = goalStatusLabel(goal);
    final coverage = goal.coverageMonthsHundredths;
    final essential = goal.monthlyEssentialCents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          deadline == null ? status : '$status · prazo ${formatDate(deadline)}',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: SpendlySpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 10,
            semanticsLabel: 'Progresso de ${goal.name}',
            semanticsValue: '$percent%',
          ),
        ),
        const SizedBox(height: SpendlySpacing.sm),
        Text(
          '${formatBrl(goal.savedCents)} de ${formatBrl(goal.targetCents)} '
          '($percent%)',
          style: textTheme.titleSmall,
        ),
        if (goal.status != GoalStatusEnum.ACHIEVED)
          Text(
            'Faltam ${formatBrl(goal.remainingCents)}',
            style: textTheme.bodySmall,
          ),
        if (goal.emergencyReserve) ...[
          const SizedBox(height: SpendlySpacing.sm),
          Text(
            coverage == null
                ? 'Sem gastos essenciais registrados para calcular a cobertura.'
                : 'Cobre ${goalCoverageLabel(coverage)} dos seus gastos '
                      'essenciais (${formatBrl(essential ?? 0)} por mês, '
                      'alvo de ${goal.reserveTargetMonths} meses)',
            style: textTheme.bodySmall,
          ),
        ],
        if (goal.emergencyReserve && goal.yieldEstimate != null)
          _YieldLine(estimate: goal.yieldEstimate!, onDetails: onYieldDetails),
      ],
    );
  }
}

class _YieldLine extends StatelessWidget {
  const _YieldLine({required this.estimate, required this.onDetails});

  final YieldEstimate estimate;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: SpendlySpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Rendimento estimado ',
                children: [
                  TextSpan(
                    text: '+ ${formatBrl(estimate.netCents)}',
                    style: TextStyle(
                      color: context.palette.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(text: ' desde ${formatDate(estimate.sinceDate)}'),
                ],
              ),
              style: textTheme.bodySmall,
            ),
          ),
          if (onDetails != null)
            TextButton(onPressed: onDetails, child: const Text('Detalhes')),
        ],
      ),
    );
  }
}
