import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../expenses/expense_actions.dart';
import '../cards/card_labels.dart';
import '../expenses/expense_labels.dart';
import 'monthly_sheet_cubit.dart';

class MonthlySheetPage extends StatelessWidget {
  const MonthlySheetPage({
    required this.month,
    this.now = DateTime.now,
    super.key,
  });

  final ReferenceMonth month;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MonthlySheetCubit(context.read<ExpenseRepository>(), month)..load(),
      child: MonthlySheetView(month: month, now: now),
    );
  }
}

class MonthlySheetView extends StatefulWidget {
  const MonthlySheetView({required this.month, required this.now, super.key});

  final ReferenceMonth month;
  final DateTime Function() now;

  @override
  State<MonthlySheetView> createState() => _MonthlySheetViewState();
}

class _MonthlySheetViewState extends State<MonthlySheetView>
    with ExpenseActions {
  @override
  ReferenceMonth get actionsMonth => widget.month;

  @override
  DateTime actionsNow() => widget.now();

  @override
  void didUpdateWidget(MonthlySheetView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month) {
      context.read<MonthlySheetCubit>().load(widget.month);
    }
  }

  Future<void> _togglePaid(MonthlyExpense item) async {
    final failure = await context.read<MonthlySheetCubit>().togglePaid(item);
    if (failure != null && mounted) {
      showMessage(failure.message);
    }
  }

  Future<void> _pickFilter<T>({
    required String title,
    required List<(T?, String)> options,
    required T? selected,
    required ValueChanged<T?> onSelected,
    Color? Function(T?)? colorOf,
  }) async {
    final choice = await showModalBottomSheet<(T?,)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: SpendlySpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SpendlySpacing.xl,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: SpendlySpacing.sm),
              for (final (value, label) in options)
                ListTile(
                  leading: colorOf?.call(value) == null
                      ? null
                      : _ColorDot(color: colorOf!(value)!),
                  title: Text(label),
                  selected: value == selected,
                  trailing: value == selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(sheetContext).pop((value,)),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice != null) {
      onSelected(choice.$1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MonthlySheetCubit>();
    final state = context.watch<MonthlySheetCubit>().state;
    final visible = state.visibleExpenses;
    return Scaffold(
      floatingActionButton: AddEntryButton(
        onExpense: openExpenseForm,
        onIncome: openIncomeForm,
      ),
      body: RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SpendlySpacing.lg,
            SpendlySpacing.lg,
            SpendlySpacing.lg,
            SpendlySpacing.xxl * 3,
          ),
          children: [
            _SummaryCard(state: state, onRetry: cubit.load),
            const SizedBox(height: SpendlySpacing.lg),
            _FilterBar(
              state: state,
              onPick: _pickFilter,
              onChanged: cubit.applyFilters,
            ),
            const SizedBox(height: SpendlySpacing.md),
            if (state.status == SheetStatus.loading)
              const Padding(
                padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                child: LinearProgressIndicator(
                  semanticsLabel: 'Carregando despesas',
                ),
              ),
            if (state.status == SheetStatus.failed && state.message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormAlert(state.message!),
                    TextButton(
                      onPressed: cubit.load,
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              ),
            if (visible.isEmpty && state.status == SheetStatus.loaded)
              Padding(
                padding: const EdgeInsets.only(top: SpendlySpacing.xl),
                child: EmptyState(
                  icon: Icons.table_chart_outlined,
                  message: state.filters.any
                      ? 'Nenhuma despesa com esses filtros.'
                      : 'Nenhuma despesa em ${state.month.label}.',
                ),
              ),
            for (final item in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
                child: SheetRow(
                  item: item,
                  updating: state.updating.contains(installmentKey(item)),
                  onTap: () => openExpenseDetails(item.expense),
                  onTogglePaid: () => _togglePaid(item),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state, required this.onRetry});

  final MonthlySheetState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final summary = state.summary;
    final error = state.summaryError;
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.palette.textSecondary);
    return SpendlyCard(
      title: 'Resumo do mês',
      child: switch ((summary, error)) {
        (_, final String error) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(error),
            TextButton(onPressed: onRetry, child: const Text('Tentar de novo')),
          ],
        ),
        (null, null) => Text('Carregando resumo…', style: muted),
        (final MonthlySummary summary, null) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TotalRow('Total do mês', summary.totalCents, emphasis: true),
            _TotalRow('Pago', summary.paidCents),
            _TotalRow('Pendente', summary.pendingCents),
            if (state.filters.narrowsSummary) ...[
              const SizedBox(height: SpendlySpacing.sm),
              Text(
                'Os totais consideram o mês inteiro, sem os filtros de '
                'categoria, forma de pagamento e status.',
                style: muted,
              ),
            ],
          ],
        ),
      },
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(this.label, this.cents, {this.emphasis = false});

  final String label;
  final int cents;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = emphasis ? textTheme.titleMedium : textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(formatBrl(cents), style: style),
        ],
      ),
    );
  }
}

typedef _FilterPicker = Future<void> Function<T>({
  required String title,
  required List<(T?, String)> options,
  required T? selected,
  required ValueChanged<T?> onSelected,
  Color? Function(T?)? colorOf,
});

const _statusLabels = {
  PaymentStatusFilter.paid: 'Pagas',
  PaymentStatusFilter.pending: 'Pendentes',
};

const _withoutCardOption = 'none';

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: const SizedBox.square(dimension: 12),
    ),
  );
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.state,
    required this.onPick,
    required this.onChanged,
  });

  final MonthlySheetState state;
  final _FilterPicker onPick;
  final ValueChanged<SheetFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    final filters = state.filters;
    final categoryName = [
      for (final category in state.categories)
        if (category.id == filters.categoryId) category.name,
    ].firstOrNull;
    final cardName = [
      for (final card in state.cards)
        if (card.id == filters.cardId) cardLabel(card),
    ].firstOrNull;
    return Wrap(
      spacing: SpendlySpacing.sm,
      runSpacing: SpendlySpacing.sm,
      children: [
        _FilterChip(
          label: 'Categoria',
          value: categoryName,
          onPressed: () => onPick<String>(
            title: 'Categoria',
            options: [
              (null, 'Todas'),
              for (final category in state.categories)
                (category.id, category.name),
            ],
            selected: filters.categoryId,
            onSelected: (id) => onChanged(filters.withCategory(id)),
          ),
        ),
        _FilterChip(
          label: 'Pagamento',
          value: paymentMethodLabels[filters.paymentMethod],
          onPressed: () => onPick<String>(
            title: 'Forma de pagamento',
            options: [
              (null, 'Todas'),
              for (final MapEntry(:key, :value) in paymentMethodLabels.entries)
                (key, value),
            ],
            selected: filters.paymentMethod,
            onSelected: (method) =>
                onChanged(filters.withPaymentMethod(method)),
          ),
        ),
        if (filters.paymentMethod == null || filters.paymentMethod == 'CREDIT')
          _FilterChip(
            label: 'Cartão',
            value: filters.withoutCard ? 'Sem cartão' : cardName,
            onPressed: () => onPick<String>(
              title: 'Cartão',
              options: [
                (null, 'Todos os cartões'),
                (_withoutCardOption, 'Sem cartão'),
                for (final card in state.cards) (card.id, cardLabel(card)),
              ],
              selected: filters.withoutCard
                  ? _withoutCardOption
                  : filters.cardId,
              colorOf: (id) => state.cards
                  .where((card) => card.id == id)
                  .map((card) => cardColor(card.color))
                  .firstOrNull,
              onSelected: (id) => onChanged(
                id == _withoutCardOption
                    ? filters.withCard(withoutCard: true)
                    : filters.withCard(cardId: id),
              ),
            ),
          ),
        _FilterChip(
          label: 'Status',
          value: _statusLabels[filters.paymentStatus],
          onPressed: () => onPick<PaymentStatusFilter>(
            title: 'Status da parcela',
            options: [
              (null, 'Todas'),
              for (final MapEntry(:key, :value) in _statusLabels.entries)
                (key, value),
            ],
            selected: filters.paymentStatus,
            onSelected: (status) =>
                onChanged(filters.withPaymentStatus(status)),
          ),
        ),
        if (filters.any)
          TextButton(
            onPressed: () => onChanged(const SheetFilters()),
            child: const Text('Limpar filtros'),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String? value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Semantics(
      button: true,
      label: 'Filtrar por $label: ${value ?? 'todas'}',
      onTap: onPressed,
      excludeSemantics: true,
      child: InputChip(
        label: Text(value == null ? label : '$label: $value'),
        selected: value != null,
        showCheckmark: false,
        onPressed: onPressed,
        avatar: const Icon(Icons.arrow_drop_down, size: 18),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

class SheetRow extends StatelessWidget {
  const SheetRow({
    required this.item,
    required this.updating,
    required this.onTap,
    required this.onTogglePaid,
    super.key,
  });

  final MonthlyExpense item;
  final bool updating;
  final VoidCallback onTap;
  final VoidCallback onTogglePaid;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final expense = item.expense;
    final installment = item.installment;
    final paid = installment.paid;
    final secondary = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    return SpendlyCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        SpendlySpacing.md,
        SpendlySpacing.md,
        SpendlySpacing.md,
        SpendlySpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  expense.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: SpendlySpacing.sm),
              Text(
                formatBrl(installment.amountCents),
                style: textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: SpendlySpacing.xs),
          Text.rich(
            TextSpan(
              style: secondary,
              children: [
                TextSpan(text: '${expense.category.name} · '),
                if (expense.card case final card?)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: _CardChip(card: card),
                    ),
                  )
                else
                  TextSpan(
                    text:
                        paymentMethodLabels[expense.paymentMethod.name] ??
                        expense.paymentMethod.name,
                  ),
                TextSpan(text: ' · vence ${formatDate(installment.dueDate)}'),
              ],
            ),
          ),
          Text(
            expense.installmentCount == 1
                ? 'À vista'
                : 'Parcela ${installment.number} de '
                      '${expense.installmentCount} · total '
                      '${formatBrl(expense.amountCents)}',
            style: secondary,
          ),
          Row(
            children: [
              const Spacer(),
              TextButton.icon(
                onPressed: updating ? null : onTogglePaid,
                style: TextButton.styleFrom(
                  foregroundColor: paid
                      ? context.palette.success
                      : context.palette.textSecondary,
                ),
                icon: updating
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        paid
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                      ),
                label: Text(
                  paid ? 'Paga' : 'Pendente',
                  semanticsLabel: paid
                      ? 'Paga. Tocar marca como pendente'
                      : 'Pendente. Tocar marca como paga',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardChip extends StatelessWidget {
  const _CardChip({required this.card});

  final Card card;

  @override
  Widget build(BuildContext context) {
    final accent = categoryColor(context, card.color);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SpendlySpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: SpendlySpacing.xs),
          Flexible(
            child: Text(
              card.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: context.palette.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
