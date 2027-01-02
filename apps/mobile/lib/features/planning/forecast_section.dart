import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/format/money_format.dart';

class ForecastSection extends StatelessWidget {
  const ForecastSection({
    required this.forecast,
    required this.month,
    required this.closed,
    super.key,
  });

  final MonthEndForecast forecast;
  final ReferenceMonth month;
  final bool closed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final secondary = textTheme.bodySmall?.copyWith(
      color: palette.textSecondary,
    );
    final negative = forecast.balanceCents < 0;
    final balanceStyle = textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      color: negative ? palette.danger : Theme.of(context).colorScheme.primary,
    );
    return SpendlyCard(
      title: closed ? 'Fechamento do mês' : 'Previsão do mês',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatBrl(forecast.balanceCents), style: balanceStyle),
          ),
          Text(
            closed
                ? 'saldo final de ${month.shortLabel}'
                : 'saldo previsto para o fim do mês',
            style: secondary,
          ),
          if (negative && !closed)
            Padding(
              padding: const EdgeInsets.only(top: SpendlySpacing.sm),
              child: Text(
                'Previsto faltar ${formatBrl(-forecast.balanceCents)} até o fim do mês.',
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (!closed) ..._upcoming(context, secondary),
        ],
      ),
    );
  }

  List<Widget> _upcoming(BuildContext context, TextStyle? secondary) {
    final palette = context.palette;
    final primary = Theme.of(context).colorScheme.primary;
    final overdue = forecast.overdueCents;
    final periods = forecast.periods;
    return [
      const SizedBox(height: SpendlySpacing.md),
      _Line('Receitas do mês', formatBrl(forecast.incomeCents)),
      _Line('Já gasto', '− ${formatBrl(forecast.spentCents)}'),
      const SizedBox(height: SpendlySpacing.md),
      Text(
        periods.isEmpty
            ? 'Ainda vai sair'
            : 'Ainda vai sair · ${formatBrl(forecast.upcomingTotalCents)}',
        style: secondary,
      ),
      if (overdue > 0)
        _PeriodRow(
          title: 'Atrasado',
          subtitle: 'vencido e não pago',
          value: formatBrl(overdue),
          color: palette.danger,
        ),
      for (final period in periods)
        _PeriodRow(
          title: _title(period),
          subtitle: _subtitle(period),
          value: formatBrl(period.totalCents),
          color: period.kind == ForecastPeriodKindEnum.SALARY_DAY
              ? primary
              : null,
        ),
      if (periods.isEmpty && overdue == 0)
        const _PeriodRow(title: 'Nada mais vence neste mês ✓'),
      const SizedBox(height: SpendlySpacing.md),
      Text(
        'Só conta o que já está lançado. Compras novas ainda vão reduzir o saldo.',
        style: secondary,
      ),
    ];
  }

  static String _title(ForecastPeriod period) => switch (period.kind) {
    ForecastPeriodKindEnum.BEFORE_SALARY => 'Até ${_day(period.end)}',
    ForecastPeriodKindEnum.SALARY_DAY => _day(period.start),
    _ => 'De ${_day(period.start)} a ${_day(period.end)}',
  };

  static String _subtitle(ForecastPeriod period) => switch (period.kind) {
    ForecastPeriodKindEnum.BEFORE_SALARY => 'antes do salário',
    ForecastPeriodKindEnum.SALARY_DAY => 'dia do salário',
    ForecastPeriodKindEnum.AFTER_SALARY => 'depois do salário',
    _ => 'até o fim do mês',
  };

  static String _day(Date date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}';
  }
}

class _PeriodRow extends StatelessWidget {
  const _PeriodRow({
    required this.title,
    this.subtitle,
    this.value,
    this.color,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.bodyLarge?.copyWith(color: color)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: textTheme.bodySmall?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (value != null)
            Text(
              value!,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: textTheme.bodyMedium)),
          const SizedBox(width: SpendlySpacing.sm),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
