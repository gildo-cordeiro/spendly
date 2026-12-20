import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';
import 'recurring_cubit.dart';
import 'recurring_form_page.dart';

class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const RecurringPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          RecurringCubit(context.read<ExpenseRepository>())..load(),
      child: const RecurringView(),
    );
  }
}

class RecurringView extends StatelessWidget {
  const RecurringView({super.key});

  void _show(BuildContext context, String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm(BuildContext context, {RecurringExpense? item}) async {
    final message = await RecurringFormPage.open(context, item: item);
    if (context.mounted) _show(context, message);
  }

  Future<void> _toggle(BuildContext context, RecurringExpense item) async {
    final failure = await context.read<RecurringCubit>().setActive(
      item,
      active: !item.active,
    );
    if (!context.mounted) return;
    _show(
      context,
      failure ??
          (item.active
              ? 'Despesa fixa desativada.'
              : 'Despesa fixa reativada.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecurringCubit>();
    final state = context.watch<RecurringCubit>().state;
    final items = state.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Despesas fixas')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: items == null ? null : () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova despesa fixa'),
      ),
      body: RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SpendlySpacing.lg,
            SpendlySpacing.md,
            SpendlySpacing.lg,
            SpendlySpacing.xxl * 3,
          ),
          children: [
            if (state.status == RecurringStatus.loading)
              const Padding(
                padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                child: LinearProgressIndicator(
                  semanticsLabel: 'Carregando despesas fixas',
                ),
              ),
            if (state.status == RecurringStatus.failed && state.message != null)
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
            if (items != null && items.isEmpty)
              const EmptyState(
                icon: Icons.repeat,
                message: 'Nenhuma despesa fixa ainda. Cadastre o aluguel, a internet e o que se repete todo mês.',
              ),
            for (final item in items ?? const <RecurringExpense>[])
              _RecurringCard(
                item: item,
                onEdit: () => _openForm(context, item: item),
                onToggle: () => _toggle(context, item),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecurringCard extends StatelessWidget {
  const _RecurringCard({
    required this.item,
    required this.onEdit,
    required this.onToggle,
  });

  final RecurringExpense item;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detail = '${item.category.name} · todo dia ${item.dayOfMonth}';
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
      child: Opacity(
        opacity: item.active ? 1 : 0.6,
        child: SpendlyCard(
          onTap: onEdit,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.active
                          ? item.description
                          : '${item.description} (desativada)',
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      detail,
                      style: textTheme.bodySmall?.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(formatBrl(item.amountCents), style: textTheme.titleSmall),
              IconButton(
                tooltip: item.active ? 'Desativar' : 'Reativar',
                onPressed: onToggle,
                icon: Icon(
                  item.active
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
