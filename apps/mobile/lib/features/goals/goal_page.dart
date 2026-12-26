import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import 'goal_detail_cubit.dart';
import 'goal_form_page.dart';
import 'goal_labels.dart';
import 'goal_progress.dart';
import 'goal_transfer_sheet.dart';
import 'goal_yield_sheet.dart';

class GoalPage extends StatelessWidget {
  const GoalPage({required this.goal, super.key});

  final Goal goal;

  static Future<void> open(BuildContext context, {required Goal goal}) {
    return Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => GoalPage(goal: goal)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GoalDetailCubit(context.read<ExpenseRepository>(), goal.id)..load(),
      child: const GoalView(),
    );
  }
}

class GoalView extends StatefulWidget {
  const GoalView({super.key});

  @override
  State<GoalView> createState() => _GoalViewState();
}

class _GoalViewState extends State<GoalView> {
  int? _cents;
  Date _date = DateTime.now().toDate();
  var _fieldKey = 0;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Data',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked.toDate());
    }
  }

  Future<void> _contribute() async {
    final cents = _cents;
    if (cents == null || cents <= 0) return;
    final saved = await context.read<GoalDetailCubit>().contribute(
      cents,
      _date,
    );
    if (saved && mounted) {
      setState(() {
        _cents = null;
        _date = DateTime.now().toDate();
        _fieldKey++;
      });
    }
  }

  Future<void> _withdraw(Goal goal) async {
    final cubit = context.read<GoalDetailCubit>();
    final result = await GoalTransferSheet.show(
      context,
      goal: goal,
      withdrawal: true,
    );
    if (result != null) {
      await cubit.withdraw(result.cents, result.date, result.note);
    }
  }

  Future<void> _toggleArchived(Goal goal) async {
    final changed = await context.read<GoalDetailCubit>().setArchived(
      archived: !goal.archived,
    );
    if (changed && mounted) {
      setState(() {
        _cents = null;
        _fieldKey++;
      });
    }
  }

  Future<void> _confirmRemoval(GoalContribution item) async {
    final cubit = context.read<GoalDetailCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover movimentação?'),
        content: Text(
          'A movimentação de ${formatBrl(item.amountCents.abs())} sai do '
          'progresso da meta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.removeContribution(item.id);
    }
  }

  Future<void> _confirmYield(GoalContribution item) async {
    final cubit = context.read<GoalDetailCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Marcar como rendimento?'),
        content: Text(
          'O depósito de ${formatBrl(item.amountCents)} passa a contar como '
          'rendimento da reserva. O saldo do mês não muda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Marcar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.markAsYield(item.id);
    }
  }

  Future<void> _yieldDetails(Goal goal) async {
    final cubit = context.read<GoalDetailCubit>();
    final choice = await GoalYieldSheet.show(context, goal);
    if (!mounted) return;
    switch (choice) {
      case GoalYieldPercent(:final percent):
        await cubit.setCdiPercent(goal, percent);
      case GoalYieldAdjust():
        final adjustment = await GoalAdjustSheet.show(context, goal);
        if (!mounted) return;
        if (adjustment != null) {
          await cubit.adjustYield(adjustment.balanceCents, adjustment.date);
        }
      case null:
        break;
    }
  }

  Future<void> _checkWithBank(Goal goal, GoalContribution item) async {
    final cubit = context.read<GoalDetailCubit>();
    final adjustment = await GoalAdjustSheet.show(
      context,
      goal,
      checking: item,
    );
    if (!mounted || adjustment == null) return;
    await cubit.adjustYield(adjustment.balanceCents, adjustment.date);
  }

  Future<void> _edit(Goal goal) async {
    final cubit = context.read<GoalDetailCubit>();
    final message = await GoalFormPage.open(context, goal: goal);
    if (message != null) {
      await cubit.load();
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GoalDetailCubit>();
    final state = context.watch<GoalDetailCubit>().state;
    final detail = state.detail;
    final goal = detail?.goal;
    return BlocListener<GoalDetailCubit, GoalDetailState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.notice!))),
      child: Scaffold(
        appBar: AppBar(
          title: Text(goal?.name ?? 'Meta'),
          actions: [
            if (goal != null) ...[
              IconButton(
                tooltip: 'Editar meta',
                icon: const Icon(Icons.edit_outlined),
                onPressed: state.busy ? null : () => _edit(goal),
              ),
              IconButton(
                tooltip: goal.archived ? 'Reativar meta' : 'Arquivar meta',
                icon: Icon(
                  goal.archived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                ),
                onPressed: state.busy ? null : () => _toggleArchived(goal),
              ),
            ],
          ],
        ),
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.all(SpendlySpacing.lg),
              children: [
                if (state.loading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                    child: LinearProgressIndicator(
                      semanticsLabel: 'Carregando meta',
                    ),
                  ),
                if (state.message != null) ...[
                  FormAlert(state.message!),
                  const SizedBox(height: SpendlySpacing.md),
                ],
                if (goal != null && detail != null) ...[
                  SpendlyCard(
                    child: GoalProgress(
                      goal: goal,
                      onYieldDetails: goal.emergencyReserve
                          ? () => _yieldDetails(goal)
                          : null,
                    ),
                  ),
                  const SizedBox(height: SpendlySpacing.lg),
                  if (!goal.archived) ...[
                    MoneyField(
                      key: ValueKey(_fieldKey),
                      label: 'Valor a guardar',
                      onChanged: (cents) => setState(() => _cents = cents),
                    ),
                    const SizedBox(height: SpendlySpacing.sm),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text('Data: ${formatDate(_date)}'),
                    ),
                    const SizedBox(height: SpendlySpacing.md),
                    SpendlyButton(
                      label: 'Guardar',
                      loading: state.busy,
                      expand: true,
                      onPressed: (_cents ?? 0) > 0 ? _contribute : null,
                    ),
                    const SizedBox(height: SpendlySpacing.sm),
                    OutlinedButton.icon(
                      onPressed: state.busy || goal.savedCents <= 0
                          ? null
                          : () => _withdraw(goal),
                      icon: const Icon(Icons.remove),
                      label: const Text('Retirar'),
                    ),
                    const SizedBox(height: SpendlySpacing.xl),
                  ],
                  Text(
                    'Movimentações',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: SpendlySpacing.sm),
                  if (detail.contributions.isEmpty)
                    const Text('Nenhuma movimentação ainda.')
                  else
                    for (final item in detail.contributions)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(formatBrl(item.amountCents.abs())),
                            ),
                            const SizedBox(width: SpendlySpacing.sm),
                            _KindChip(kind: item.kind),
                            if (item.automatic) ...[
                              const SizedBox(width: SpendlySpacing.xs),
                              const _AutomaticChip(),
                            ],
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${formatDate(item.date)} · '
                              '${item.automatic ? 'lançado pelo Spendly' : item.registeredByName}'
                              '${item.note == null ? '' : ' · ${item.note}'}',
                            ),
                            if (item.automatic)
                              TextButton(
                                onPressed: state.busy
                                    ? null
                                    : () => _checkWithBank(goal, item),
                                child: const Text('Conferir com o banco'),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (goal.emergencyReserve &&
                                item.kind == GoalContributionKindEnum.DEPOSIT)
                              IconButton(
                                tooltip:
                                    'Marcar ${formatBrl(item.amountCents)} '
                                    'como rendimento',
                                icon: const Icon(Icons.trending_up),
                                onPressed: state.busy
                                    ? null
                                    : () => _confirmYield(item),
                              ),
                            if (!item.automatic)
                              IconButton(
                                tooltip:
                                    'Remover movimentação de '
                                    '${formatBrl(item.amountCents.abs())}',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: state.busy
                                    ? null
                                    : () => _confirmRemoval(item),
                              ),
                          ],
                        ),
                      ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({required this.kind});

  final GoalContributionKindEnum kind;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (background, foreground) = switch (kind) {
      GoalContributionKindEnum.YIELD => (
        palette.success.withValues(alpha: 0.16),
        palette.success,
      ),
      GoalContributionKindEnum.WITHDRAWAL => (
        palette.border,
        palette.textSecondary,
      ),
      _ => (palette.accentSurface, palette.onAccentSurface),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          contributionKindLabel(kind),
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

class _AutomaticChip extends StatelessWidget {
  const _AutomaticChip();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.accentSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          'Automático',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: palette.onAccentSurface),
        ),
      ),
    );
  }
}
