import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';
import '../expenses/category_picker.dart';
import '../expenses/expense_labels.dart';
import 'categories_cubit.dart';
import 'category_changes.dart';
import 'category_form_page.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({required this.month, super.key});

  final ReferenceMonth month;

  static Future<void> open(
    BuildContext context, {
    required ReferenceMonth month,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => CategoriesPage(month: month)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CategoriesCubit(context.read<ExpenseRepository>(), month)..load(),
      child: const CategoriesView(),
    );
  }
}

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  Future<void> _openForm(BuildContext context, [Category? category]) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await CategoryFormPage.open(
      context,
      categories: context.read<CategoriesCubit>().state.all,
      category: category,
    );
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoriesCubit>();
    final state = context.watch<CategoriesCubit>().state;
    final active = state.active;
    final archived = state.archived;
    final changes = {
      for (final change in state.comparison?.items ?? const <CategoryChange>[])
        change.category.id: change,
    };
    final groups = [
      for (final MapEntry(key: group, value: label)
          in budgetGroupLabels.entries)
        (
          group,
          label,
          [
            for (final category in active)
              if (_groupOf(category) == group) category,
          ],
        ),
    ].where((group) => group.$3.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorias'),
        actions: [
          MonthPicker(value: state.month, compact: true, onChanged: cubit.load),
          const SizedBox(width: SpendlySpacing.xs),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: state.categories == null ? null : () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova categoria'),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              SpendlySpacing.lg,
              SpendlySpacing.md,
              SpendlySpacing.lg,
              SpendlySpacing.xxl * 3,
            ),
            children: [
              Text(
                'Gasto em ${state.month.label}',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.palette.textSecondary),
              ),
              const SizedBox(height: SpendlySpacing.sm),
              if (state.comparison case final comparison?)
                ChangesCard(comparison: comparison),
              if (state.status == CategoriesStatus.loading)
                const Padding(
                  padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                  child: LinearProgressIndicator(
                    semanticsLabel: 'Carregando categorias',
                  ),
                ),
              if (state.status == CategoriesStatus.failed &&
                  state.message != null)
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
              if (state.categories != null &&
                  active.isEmpty &&
                  state.activeIncome.isEmpty)
                const EmptyState(
                  icon: Icons.category_outlined,
                  message:
                      'Nenhuma categoria ativa. Crie uma para organizar '
                      'suas despesas.',
                ),
              for (final (group, label, items) in groups) ...[
                _GroupHeader(label: label, icon: budgetGroupIcons[group.name]),
                SpendlyCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final category in items)
                        _CategoryRow(
                          category: category,
                          spending: state.spentCents,
                          limit: state.limits?[category.id],
                          change: changes[category.id],
                          onTap: () => _openForm(context, category),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: SpendlySpacing.md),
              ],
              if (state.activeIncome.isNotEmpty) ...[
                const _GroupHeader(label: 'Receitas', icon: Icons.south_west),
                SpendlyCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final category in state.activeIncome)
                        _CategoryRow(
                          category: category,
                          spending: null,
                          onTap: () => _openForm(context, category),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: SpendlySpacing.md),
              ],
              if (archived.isNotEmpty)
                SpendlyCard(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: const Icon(Icons.archive_outlined),
                    title: Text('Arquivadas (${archived.length})'),
                    children: [
                      for (final category in archived)
                        _CategoryRow(
                          category: category,
                          spending: category.kind == CategoryKindEnum.INCOME
                              ? null
                              : state.spentCents,
                          onTap: () => _openForm(context, category),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

CategoryBudgetGroupEnum _groupOf(Category category) =>
    budgetGroupLabels.containsKey(category.budgetGroup)
    ? category.budgetGroup
    : CategoryBudgetGroupEnum.UNCLASSIFIED;

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, required this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SpendlySpacing.xs,
        SpendlySpacing.md,
        SpendlySpacing.xs,
        SpendlySpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: context.palette.textSecondary),
              const SizedBox(width: SpendlySpacing.sm),
            ],
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: context.palette.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.spending,
    required this.onTap,
    this.limit,
    this.change,
  });

  final Category category;
  final Map<String, int>? spending;
  final CategoryLimit? limit;
  final CategoryChange? change;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final spending = this.spending;
    final spent = spending?[category.id];
    final change = this.change;
    final isIncome = category.kind == CategoryKindEnum.INCOME;
    final amount = switch ((spending, spent)) {
      _ when isIncome => 'Receita',
      (null, _) => 'Gasto indisponível',
      (_, null) => 'Sem gastos',
      (_, final cents?) => formatBrl(cents),
    };
    return Semantics(
      button: true,
      label: [
        category.name,
        amount,
        if (change != null) 'variação ${changeLabel(change)}',
      ].join(', '),
      hint: 'Editar categoria',
      onTap: onTap,
      excludeSemantics: true,
      child: ListTile(
        onTap: onTap,
        leading: CategoryAvatar(category: category, size: 40),
        title: Text(
          category.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: category.archived
              ? textTheme.bodyLarge?.copyWith(
                  color: context.palette.textSecondary,
                )
              : null,
        ),
        subtitle: limit == null ? null : _LimitProgress(limit: limit!),
        trailing: isIncome
            ? Text(
                amount,
                style: textTheme.bodySmall?.copyWith(
                  color: context.palette.textSecondary,
                ),
              )
            : spending == null
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      amount,
                      style: spent == null
                          ? textTheme.bodySmall?.copyWith(
                              color: context.palette.textSecondary,
                            )
                          : textTheme.titleSmall,
                    ),
                    if (change != null) ChangeChip(change: change),
                  ],
                ),
              ),
      ),
    );
  }
}

class _LimitProgress extends StatelessWidget {
  const _LimitProgress({required this.limit});

  final CategoryLimit limit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = switch (limit.status) {
      CategoryLimitStatusEnum.EXCEEDED => palette.danger,
      CategoryLimitStatusEnum.NEAR_LIMIT => palette.warning,
      _ => palette.primary,
    };
    final percent = limit.usedBasisPoints ~/ 100;
    final label = limit.status == CategoryLimitStatusEnum.EXCEEDED
        ? 'Estourou o limite de ${formatBrl(limit.limitCents)}'
        : '$percent% de ${formatBrl(limit.limitCents)}';
    return Padding(
      padding: const EdgeInsets.only(top: SpendlySpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: (limit.usedBasisPoints / 10000).clamp(0, 1).toDouble(),
            color: color,
            backgroundColor: palette.border,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            semanticsLabel: 'Uso do limite da categoria',
            semanticsValue: '$percent%',
          ),
          const SizedBox(height: SpendlySpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: limit.status == CategoryLimitStatusEnum.EXCEEDED
                  ? palette.danger
                  : palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
