import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';
import 'installment_schedule_cubit.dart';

class InstallmentSchedulePage extends StatelessWidget {
  const InstallmentSchedulePage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const InstallmentSchedulePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          InstallmentScheduleCubit(context.read<ExpenseRepository>())..load(),
      child: const InstallmentScheduleView(),
    );
  }
}

class InstallmentScheduleView extends StatelessWidget {
  const InstallmentScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InstallmentScheduleCubit>();
    final state = context.watch<InstallmentScheduleCubit>().state;
    final schedule = state.schedule;
    final selected = state.selected;
    return Scaffold(
      appBar: AppBar(title: const Text('Parcelas por mês')),
      body: RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          padding: const EdgeInsets.all(SpendlySpacing.lg),
          children: [
            Row(
              children: [
                for (final range in ScheduleRange.values) ...[
                  Expanded(
                    child: ChoicePill(
                      label: range.label,
                      selected: state.range == range,
                      onSelected: () => cubit.load(range: range),
                    ),
                  ),
                  if (range != ScheduleRange.values.last)
                    const SizedBox(width: SpendlySpacing.sm),
                ],
              ],
            ),
            const SizedBox(height: SpendlySpacing.md),
            if (state.status == InstallmentScheduleStatus.loading)
              const Padding(
                padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                child: LinearProgressIndicator(
                  semanticsLabel: 'Carregando as parcelas',
                ),
              ),
            if (state.message != null) ...[
              FormAlert(state.message!),
              if (state.status == InstallmentScheduleStatus.failed)
                TextButton(
                  onPressed: cubit.load,
                  child: const Text('Tentar de novo'),
                ),
            ],
            if (schedule != null && schedule.purchases.isEmpty)
              const SpendlyCard(
                child: Text('Nenhuma compra parcelada em aberto.'),
              ),
            if (schedule != null &&
                schedule.purchases.isNotEmpty &&
                selected != null) ...[
              _Hero(month: selected),
              const SizedBox(height: SpendlySpacing.md),
              _MonthsChart(
                months: schedule.months.toList(),
                selected: selected.month,
                onSelected: cubit.select,
              ),
              const SizedBox(height: SpendlySpacing.md),
              _MonthDetails(month: selected),
              const SizedBox(height: SpendlySpacing.md),
              _PurchasesCard(purchases: schedule.purchases.toList()),
            ],
          ],
        ),
      ),
    );
  }
}

String _purchaseCount(int count) => count == 1 ? '1 compra' : '$count compras';

class _Hero extends StatelessWidget {
  const _Hero({required this.month});

  final ScheduleMonth month;

  @override
  Widget build(BuildContext context) {
    final reference = ReferenceMonth.parse(month.month);
    final ending = month.items.where((item) => item.last).length;
    final relieves = month.endingCents > 0;
    final textTheme = Theme.of(context).textTheme;
    final onPrimary = context.palette.onPrimary;
    return Container(
      padding: const EdgeInsets.all(SpendlySpacing.lg),
      decoration: BoxDecoration(
        color: context.palette.primary,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            relieves
                ? 'Em ${reference.next.label} você paga'
                : 'Parcelas de ${reference.label}',
            style: textTheme.bodyMedium?.copyWith(color: onPrimary),
          ),
          const SizedBox(height: SpendlySpacing.xs),
          Text(
            relieves
                ? '${formatBrl(month.endingCents)} a menos'
                : formatBrl(month.totalCents),
            style: textTheme.headlineSmall?.copyWith(
              color: onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: SpendlySpacing.xs),
          Text(
            relieves
                ? '${_purchaseCount(ending)} ${ending == 1 ? 'acaba' : 'acabam'} em ${reference.label}; '
                      'as parcelas do mês somam ${formatBrl(month.totalCents)}.'
                : 'Nenhuma compra acaba neste mês.',
            style: textTheme.bodyMedium?.copyWith(color: onPrimary),
          ),
        ],
      ),
    );
  }
}

class _MonthsChart extends StatelessWidget {
  const _MonthsChart({
    required this.months,
    required this.selected,
    required this.onSelected,
  });

  static const _barHeight = 96.0;
  static const _barWidth = 52.0;

  final List<ScheduleMonth> months;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final highest = months.fold<int>(
      0,
      (top, month) => month.totalCents > top ? month.totalCents : top,
    );
    final textTheme = Theme.of(context).textTheme;
    return SpendlyCard(
      padding: const EdgeInsets.symmetric(
        horizontal: SpendlySpacing.sm,
        vertical: SpendlySpacing.md,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final month in months)
              _Bar(
                month: month,
                width: _barWidth,
                height: highest == 0
                    ? 4
                    : (_barHeight * month.totalCents / highest).clamp(
                        4,
                        _barHeight,
                      ),
                selected: month.month == selected,
                labelStyle: textTheme.labelSmall,
                onTap: () => onSelected(month.month),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.month,
    required this.width,
    required this.height,
    required this.selected,
    required this.labelStyle,
    required this.onTap,
  });

  final ScheduleMonth month;
  final double width;
  final double height;
  final bool selected;
  final TextStyle? labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reference = ReferenceMonth.parse(month.month);
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: '${reference.label}: ${formatBrl(month.totalCents)}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatCents(month.totalCents).split(',').first,
                style: labelStyle?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: SpendlySpacing.xs),
              Container(
                width: width - SpendlySpacing.md,
                height: height,
                decoration: BoxDecoration(
                  color: selected ? palette.primary : palette.secondary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(SpendlySpacing.radiusSm),
                  ),
                ),
              ),
              const SizedBox(height: SpendlySpacing.xs),
              Text(
                reference.shortLabel.split(' ').first,
                style: labelStyle?.copyWith(
                  color: selected ? palette.primary : palette.textSecondary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthDetails extends StatelessWidget {
  const _MonthDetails({required this.month});

  final ScheduleMonth month;

  @override
  Widget build(BuildContext context) {
    final reference = ReferenceMonth.parse(month.month);
    final ending = [
      for (final item in month.items)
        if (item.last) item,
    ];
    final continuing = [
      for (final item in month.items)
        if (!item.last) item,
    ];
    if (month.items.isEmpty) {
      return SpendlyCard(
        title: reference.label,
        child: const Text('Nenhuma parcela vence neste mês.'),
      );
    }
    return SpendlyCard(
      title: '${reference.label} · ${formatBrl(month.totalCents)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ending.isNotEmpty) ...[
            _SectionLabel(
              'Acabam neste mês · ${_purchaseCount(ending.length)}',
            ),
            for (final item in ending) _ItemRow(item: item),
          ],
          if (continuing.isNotEmpty) ...[
            if (ending.isNotEmpty) const SizedBox(height: SpendlySpacing.md),
            _SectionLabel('Continuam · ${_purchaseCount(continuing.length)}'),
            for (final item in continuing) _ItemRow(item: item),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.xs),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: context.palette.textSecondary),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final ScheduleItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.description, style: textTheme.bodyLarge),
                Text(
                  'parcela ${item.number} de ${item.installmentCount}'
                  '${item.paid ? ' · paga' : ''}',
                  style: secondary,
                ),
              ],
            ),
          ),
          Text(
            formatBrl(item.amountCents),
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _PurchasesCard extends StatelessWidget {
  const _PurchasesCard({required this.purchases});

  final List<SchedulePurchase> purchases;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    return SpendlyCard(
      title: 'Todas as compras parceladas',
      child: Column(
        children: [
          for (final purchase in purchases)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(purchase.description, style: textTheme.bodyLarge),
                        Text(
                          'parcela ${purchase.nextNumber} de '
                          '${purchase.installmentCount} · '
                          '${formatBrl(purchase.installmentCents)}',
                          style: secondary,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'falta ${formatBrl(purchase.remainingCents)}',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'acaba em ${ReferenceMonth.fromDate(purchase.lastDueDate.toDateTime()).shortLabel}',
                        style: secondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
