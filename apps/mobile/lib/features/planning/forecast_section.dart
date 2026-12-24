import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/money_format.dart';

class ForecastSection extends StatelessWidget {
  const ForecastSection({required this.forecast, super.key});

  final MonthEndForecast forecast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final secondary = textTheme.bodySmall?.copyWith(
      color: palette.textSecondary,
    );
    final negative = forecast.balanceCents < 0;
    return SpendlyCard(
      title: 'Previsão do mês',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatBrl(forecast.balanceCents),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: negative
                    ? palette.danger
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          Text('saldo previsto para o fim do mês', style: secondary),
          if (negative)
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
          const SizedBox(height: SpendlySpacing.md),
          _Line('Receitas do mês', formatBrl(forecast.incomeCents)),
          _Line('Já gasto', '− ${formatBrl(forecast.spentCents)}'),
          _Line(
            'Parcelas a vencer',
            '− ${formatBrl(forecast.upcomingInstallmentsCents)}',
          ),
          _Line(
            'Fixas a vencer',
            '− ${formatBrl(forecast.upcomingFixedCents)}',
          ),
          if (forecast.upcoming.isNotEmpty) ...[
            const SizedBox(height: SpendlySpacing.md),
            Text('Ainda vence no mês', style: secondary),
            const SizedBox(height: SpendlySpacing.xs),
            for (final item in forecast.upcoming)
              _Line(
                '${_day(item)} ${item.description}${item.fixed ? ' (fixa)' : ''}',
                formatBrl(item.amountCents),
              ),
          ],
          const SizedBox(height: SpendlySpacing.md),
          Text(
            'Só conta o que já está lançado. Compras novas ainda vão reduzir o saldo.',
            style: secondary,
          ),
        ],
      ),
    );
  }

  static String _day(ForecastItem item) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(item.dueDate.day)}/${twoDigits(item.dueDate.month)}';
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
