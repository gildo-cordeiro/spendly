import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import 'goal_detail_cubit.dart';
import 'goal_form_page.dart';
import 'goal_progress.dart';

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
    final result = await showModalBottomSheet<_Withdrawal>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _WithdrawalSheet(goal: goal),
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
                  SpendlyCard(child: GoalProgress(goal: goal)),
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
                        title: Text(
                          item.amountCents < 0
                              ? 'Retirada de ${formatBrl(-item.amountCents)}'
                              : formatBrl(item.amountCents),
                        ),
                        subtitle: Text(
                          '${formatDate(item.date)} · ${item.registeredByName}'
                          '${item.note == null ? '' : ' · ${item.note}'}',
                        ),
                        trailing: IconButton(
                          tooltip:
                              'Remover movimentação de '
                              '${formatBrl(item.amountCents.abs())}',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: state.busy
                              ? null
                              : () => _confirmRemoval(item),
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

class _Withdrawal {
  const _Withdrawal(this.cents, this.date, this.note);

  final int cents;
  final Date date;
  final String? note;
}

class _WithdrawalSheet extends StatefulWidget {
  const _WithdrawalSheet({required this.goal});

  final Goal goal;

  @override
  State<_WithdrawalSheet> createState() => _WithdrawalSheetState();
}

class _WithdrawalSheetState extends State<_WithdrawalSheet> {
  final _note = TextEditingController();
  int? _cents;
  Date _date = DateTime.now().toDate();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Data da retirada',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked.toDate());
    }
  }

  @override
  Widget build(BuildContext context) {
    final cents = _cents;
    final valid =
        cents != null && cents > 0 && cents <= widget.goal.savedCents;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + SpendlySpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Retirar de ${widget.goal.name}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: SpendlySpacing.xs),
          Text(
            'É uma transferência: o valor volta para o saldo do mês e não '
            'conta como receita. Guardado: '
            '${formatBrl(widget.goal.savedCents)}.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: SpendlySpacing.md),
          MoneyField(
            label: 'Valor a retirar',
            onChanged: (value) => setState(() => _cents = value),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event_outlined),
            label: Text('Data: ${formatDate(_date)}'),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          SpendlyTextField(label: 'Motivo (opcional)', controller: _note),
          const SizedBox(height: SpendlySpacing.md),
          SpendlyButton(
            label: 'Retirar',
            expand: true,
            onPressed: valid
                ? () {
                    final note = _note.text.trim();
                    Navigator.of(context).pop(
                      _Withdrawal(cents, _date, note.isEmpty ? null : note),
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
