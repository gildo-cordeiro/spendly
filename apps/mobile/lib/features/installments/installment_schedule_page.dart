import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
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

final _hexColor = RegExp(r'^#[0-9A-Fa-f]{6}$');

Color _cardColor(BuildContext context, String hex) => _hexColor.hasMatch(hex)
    ? Color(int.parse('FF${hex.substring(1)}', radix: 16))
    : context.palette.textSecondary;

({int totalCents, int endingCents, int endingCount}) _totalsOf(
  ScheduleMonth? month,
  String key,
) {
  if (month == null) {
    return (totalCents: 0, endingCents: 0, endingCount: 0);
  }
  if (key == allCardsKey) {
    return (
      totalCents: month.totalCents,
      endingCents: month.endingCents,
      endingCount: month.endingCount,
    );
  }
  for (final entry in month.byCard) {
    if (cardKeyOf(entry.cardId) == key) {
      return (
        totalCents: entry.totalCents,
        endingCents: entry.endingCents,
        endingCount: entry.endingCount,
      );
    }
  }
  return (totalCents: 0, endingCents: 0, endingCount: 0);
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
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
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
                  selected != null)
                ..._content(context, state, schedule, selected),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    InstallmentScheduleState state,
    InstallmentSchedule schedule,
    ScheduleMonth selected,
  ) {
    final cubit = context.read<InstallmentScheduleCubit>();
    final hasNoCard = schedule.months.any(
      (month) => month.byCard.any((entry) => entry.cardId == null),
    );
    final tabs = [
      (key: allCardsKey, label: 'Todos', color: null as Color?),
      for (final card in schedule.cards)
        (
          key: card.id,
          label: card.name,
          color: _cardColor(context, card.color) as Color?,
        ),
      if (hasNoCard)
        (key: noCardKey, label: 'Sem cartão', color: null as Color?),
    ];
    final key = tabs.any((tab) => tab.key == state.selectedCard)
        ? state.selectedCard
        : allCardsKey;
    final cards = {for (final card in schedule.cards) card.id: card};
    final items = [
      for (final item in selected.items)
        if (key == allCardsKey || cardKeyOf(item.cardId) == key) item,
    ];
    final next = schedule.months
        .where(
          (month) =>
              month.month == ReferenceMonth.parse(selected.month).next.toApi(),
        )
        .firstOrNull;
    return [
      SizedBox(
        height: MediaQuery.textScalerOf(context).scale(64),
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final tab in tabs)
              Padding(
                padding: const EdgeInsets.only(right: SpendlySpacing.sm),
                child: _CardTab(
                  label: tab.label,
                  color: tab.color,
                  value: _totalsOf(selected, tab.key).totalCents,
                  selected: tab.key == key,
                  onTap: () => cubit.selectCard(tab.key),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: SpendlySpacing.md),
      _Hero(
        month: selected,
        totals: _totalsOf(selected, key),
        nextTotal: next == null ? null : _totalsOf(next, key).totalCents,
        cardName: key == allCardsKey || key == noCardKey
            ? null
            : cards[key]?.name,
      ),
      const SizedBox(height: SpendlySpacing.md),
      _MonthsChart(
        months: schedule.months.toList(),
        cardKey: key,
        selected: selected.month,
        onSelected: cubit.select,
      ),
      const SizedBox(height: SpendlySpacing.md),
      if (items.isEmpty)
        const SpendlyCard(child: Text('Nenhuma parcela vence neste mês.'))
      else
        SpendlyCard(
          child: Column(
            children: [
              for (final item in items)
                _ItemRow(
                  item: item,
                  card: key == allCardsKey ? cards[item.cardId] : null,
                  showCardName: key == allCardsKey,
                  onTap: () => _openDetails(
                    context,
                    item,
                    schedule.purchases
                        .where((p) => p.expenseId == item.expenseId)
                        .firstOrNull,
                  ),
                ),
            ],
          ),
        ),
    ];
  }

  void _openDetails(
    BuildContext context,
    ScheduleItem item,
    SchedulePurchase? purchase,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => _PurchaseSheet(item: item, purchase: purchase),
    );
  }
}

class _CardTab extends StatelessWidget {
  const _CardTab({
    required this.label,
    required this.color,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color? color;
  final int value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final foreground = selected ? palette.onPrimary : palette.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label: ${formatBrl(value)}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? palette.primary : palette.surface,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(SpendlySpacing.radiusLg),
          child: Container(
            constraints: const BoxConstraints(minWidth: 104),
            padding: const EdgeInsets.symmetric(
              horizontal: SpendlySpacing.md,
              vertical: SpendlySpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SpendlySpacing.radiusLg),
              border: Border.all(
                color: selected ? palette.primary : palette.border,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (color != null) ...[
                      _Dot(color: color!),
                      const SizedBox(width: SpendlySpacing.xs),
                    ],
                    Text(
                      label,
                      style: textTheme.labelSmall?.copyWith(color: foreground),
                    ),
                  ],
                ),
                Text(
                  formatBrl(value),
                  style: textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.month,
    required this.totals,
    required this.nextTotal,
    required this.cardName,
  });

  final ScheduleMonth month;
  final ({int totalCents, int endingCents, int endingCount}) totals;
  final int? nextTotal;
  final String? cardName;

  @override
  Widget build(BuildContext context) {
    final reference = ReferenceMonth.parse(month.month);
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final ending = totals.endingCount;
    final hint = ending == 0
        ? 'Nenhuma compra acaba neste mês'
        : '$ending ${ending == 1 ? 'acaba' : 'acabam'} · '
              '${reference.next.label.split(' ').first.toLowerCase()} '
              '${nextTotal == null ? 'fica fora do período' : 'cai para ${formatBrl(nextTotal!)}'}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          cardName == null ? reference.label : '$cardName · ${reference.label}',
          style: textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
        ),
        Text(
          formatBrl(totals.totalCents),
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: SpendlySpacing.xs),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SpendlySpacing.md,
            vertical: SpendlySpacing.xs,
          ),
          decoration: BoxDecoration(
            color: palette.accentSurface,
            borderRadius: BorderRadius.circular(SpendlySpacing.radiusLg),
          ),
          child: Text(
            hint,
            style: textTheme.bodySmall?.copyWith(
              color: palette.onAccentSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthsChart extends StatelessWidget {
  const _MonthsChart({
    required this.months,
    required this.cardKey,
    required this.selected,
    required this.onSelected,
  });

  static const _barHeight = 96.0;
  static const _barWidth = 52.0;

  final List<ScheduleMonth> months;
  final String cardKey;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final values = [
      for (final month in months) _totalsOf(month, cardKey).totalCents,
    ];
    final highest = values.fold<int>(0, (top, v) => v > top ? v : top);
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
            for (var i = 0; i < months.length; i++)
              _Bar(
                month: months[i].month,
                cents: values[i],
                width: _barWidth,
                height: highest == 0
                    ? 4
                    : (_barHeight * values[i] / highest).clamp(4, _barHeight),
                selected: months[i].month == selected,
                labelStyle: textTheme.labelSmall,
                onTap: () => onSelected(months[i].month),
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
    required this.cents,
    required this.width,
    required this.height,
    required this.selected,
    required this.labelStyle,
    required this.onTap,
  });

  final String month;
  final int cents;
  final double width;
  final double height;
  final bool selected;
  final TextStyle? labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reference = ReferenceMonth.parse(month);
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: '${reference.label}: ${formatBrl(cents)}',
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
                formatCents(cents).split(',').first,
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

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.card,
    required this.showCardName,
    required this.onTap,
  });

  final ScheduleItem item;
  final Card? card;
  final bool showCardName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final secondary = textTheme.bodySmall?.copyWith(
      color: palette.textSecondary,
    );
    final progress = 'parcela ${item.number} de ${item.installmentCount}';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.description,
                          style: textTheme.bodyLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item.last) ...[
                        const SizedBox(width: SpendlySpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SpendlySpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: palette.accentSurface,
                            borderRadius: BorderRadius.circular(
                              SpendlySpacing.radiusLg,
                            ),
                          ),
                          child: Text(
                            'última',
                            style: textTheme.labelSmall?.copyWith(
                              color: palette.onAccentSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Row(
                    children: [
                      if (showCardName && card != null) ...[
                        _Dot(color: _cardColor(context, card!.color)),
                        const SizedBox(width: SpendlySpacing.xs),
                        Text('${card!.name} · ', style: secondary),
                      ],
                      Text(
                        showCardName && card == null
                            ? 'Sem cartão · $progress'
                            : progress,
                        style: secondary,
                      ),
                    ],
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
      ),
    );
  }
}

class _PurchaseSheet extends StatelessWidget {
  const _PurchaseSheet({required this.item, required this.purchase});

  final ScheduleItem item;
  final SchedulePurchase? purchase;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final month = ReferenceMonth.fromDate(item.dueDate.toDateTime());
    final rows = [
      (
        'Parcela de ${month.label.split(' ').first.toLowerCase()}',
        '${item.number} de ${item.installmentCount} · ${formatBrl(item.amountCents)}',
      ),
      if (purchase != null) ...[
        ('Falta pagar', formatBrl(purchase!.remainingCents)),
        (
          'Última parcela',
          ReferenceMonth.fromDate(purchase!.lastDueDate.toDateTime()).label
              .toLowerCase(),
        ),
      ],
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SpendlySpacing.xl,
          0,
          SpendlySpacing.xl,
          SpendlySpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.description, style: textTheme.titleLarge),
            Text(
              item.category.name,
              style: textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: SpendlySpacing.md),
            LinearProgressIndicator(
              value: item.number / item.installmentCount,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              'Parcela ${item.number} de ${item.installmentCount}',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: SpendlySpacing.sm),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: SpendlySpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    Text(
                      value,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
