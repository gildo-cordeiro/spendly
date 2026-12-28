import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';

String _day(Date date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}';

class SpendableSection extends StatelessWidget {
  const SpendableSection({required this.spendable, super.key});

  final Spendable spendable;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final negative = spendable.spendableCents < 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Posso gastar', style: textTheme.bodyMedium)),
            Text(
              'até ${_day(spendable.until)}',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
        Text(
          formatBrl(spendable.spendableCents),
          style: textTheme.headlineMedium?.copyWith(
            color: negative ? palette.danger : palette.success,
            fontWeight: FontWeight.w700,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                'conta − o que vence até lá',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _SpendableSheet.show(context, spendable),
              child: const Text('Ver a conta'),
            ),
          ],
        ),
      ],
    );
  }
}

class SpendableSetupPrompt extends StatelessWidget {
  const SpendableSetupPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Quanto posso gastar', style: textTheme.bodyMedium),
        Text(
          'Informe o saldo da conta uma vez para ver quanto você pode gastar '
          'até o próximo salário.',
          style: textTheme.bodySmall?.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
        const SizedBox(height: SpendlySpacing.sm),
        SpendlyButton.secondary(
          label: 'Informar o saldo da conta',
          onPressed: () => _AccountBalanceSheet.show(context),
        ),
      ],
    );
  }
}

class _SpendableSheet extends StatefulWidget {
  const _SpendableSheet({required this.spendable});

  final Spendable spendable;

  static Future<void> show(BuildContext context, Spendable spendable) {
    final repository = context.read<ExpenseRepository>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RepositoryProvider.value(
        value: repository,
        child: SafeArea(child: _SpendableSheet(spendable: spendable)),
      ),
    );
  }

  @override
  State<_SpendableSheet> createState() => _SpendableSheetState();
}

class _SpendableSheetState extends State<_SpendableSheet> {
  var _busy = false;
  String? _error;

  Future<void> _received(PendingIncome income) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      await context.read<ExpenseRepository>().markIncomeReceived(income.id);
      if (mounted) navigator.pop();
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spendable = widget.spendable;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SpendlySpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Quanto posso gastar', style: textTheme.titleMedium),
          Text(
            'até ${_day(spendable.until)}',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Text(
            formatBrl(spendable.spendableCents),
            style: textTheme.headlineMedium?.copyWith(
              color: spendable.spendableCents < 0
                  ? palette.danger
                  : palette.success,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: SpendlySpacing.sm),
            FormAlert(error),
          ],
          const Divider(height: SpendlySpacing.xl),
          _Line('Saldo na conta', formatBrl(spendable.accountBalanceCents)),
          Text(
            'calculado: receitas − pagos − guardado em metas',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
          if (spendable.pendingReceipts.isNotEmpty) ...[
            const SizedBox(height: SpendlySpacing.lg),
            Text('JÁ CAIU?', style: textTheme.labelMedium),
            for (final income in spendable.pendingReceipts)
              Row(
                children: [
                  Expanded(
                    child: _Line(
                      income.description,
                      '${_day(income.date)} · ${formatBrl(income.amountCents)}',
                    ),
                  ),
                  Semantics(
                    label: 'Marcar ${income.description} como recebida',
                    excludeSemantics: true,
                    child: TextButton(
                      onPressed: _busy ? null : () => _received(income),
                      child: const Text('Já caiu'),
                    ),
                  ),
                ],
              ),
          ],
          const SizedBox(height: SpendlySpacing.lg),
          Text(
            'AINDA VENCE ATÉ ${_day(spendable.until)}',
            style: textTheme.labelMedium,
          ),
          if (spendable.payables.isEmpty)
            Text(
              'Nada pendente nesse período.',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          for (final payable in spendable.payables)
            _Line(
              '${payable.description} · ${_day(payable.dueDate)}',
              '− ${formatBrl(payable.amountCents)}',
              color: palette.danger,
            ),
          if (spendable.savingsMissingCents > 0)
            _Line(
              'Falta guardar no mês',
              '− ${formatBrl(spendable.savingsMissingCents)}',
              color: palette.danger,
            ),
          const SizedBox(height: SpendlySpacing.lg),
          SpendlyButton.secondary(
            label: 'Fechar',
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: textTheme.bodyMedium)),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountBalanceSheet extends StatefulWidget {
  const _AccountBalanceSheet();

  static Future<void> show(BuildContext context) {
    final repository = context.read<ExpenseRepository>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RepositoryProvider.value(
        value: repository,
        child: const SafeArea(child: _AccountBalanceSheet()),
      ),
    );
  }

  @override
  State<_AccountBalanceSheet> createState() => _AccountBalanceSheetState();
}

class _AccountBalanceSheetState extends State<_AccountBalanceSheet> {
  var _incomes = <PendingIncome>[];
  var _loaded = false;
  final _received = <String>{};
  int? _balance;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadIncomes();
  }

  Future<void> _loadIncomes() async {
    try {
      final state = await context.read<ExpenseRepository>().accountBalance();
      if (mounted) {
        setState(() {
          _incomes = state.futureIncomes.toList();
          _loaded = true;
        });
      }
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    }
  }

  Future<void> _save() async {
    final balance = _balance;
    if (balance == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      await context.read<ExpenseRepository>().startAccountBalance(
        StartAccountBalanceRequest(
          (builder) => builder
            ..balanceCents = balance
            ..receivedIncomeIds.replace(_received),
        ),
      );
      if (mounted) navigator.pop();
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + SpendlySpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Com quanto você começa?', style: textTheme.titleMedium),
          const SizedBox(height: SpendlySpacing.sm),
          Text(
            'Informe o saldo da conta hoje, uma única vez. Depois o Spendly '
            'calcula sozinho pelas receitas, pagamentos e metas.',
            style: textTheme.bodySmall?.copyWith(
              color: context.palette.textSecondary,
            ),
          ),
          const SizedBox(height: SpendlySpacing.md),
          MoneyField(
            label: 'Saldo da conta hoje',
            enabled: !_busy,
            onChanged: (value) => setState(() => _balance = value),
          ),
          if (_incomes.isNotEmpty) ...[
            const SizedBox(height: SpendlySpacing.md),
            Text(
              'RECEITAS COM DATA FUTURA: JÁ CAÍRAM?',
              style: textTheme.labelMedium,
            ),
            for (final income in _incomes)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _received.contains(income.id),
                title: Text(
                  '${income.description} · ${_day(income.date)} · '
                  '${formatBrl(income.amountCents)}',
                ),
                onChanged: _busy
                    ? null
                    : (checked) => setState(() {
                        if (checked ?? false) {
                          _received.add(income.id);
                        } else {
                          _received.remove(income.id);
                        }
                      }),
              ),
          ],
          if (_error case final error?) ...[
            const SizedBox(height: SpendlySpacing.sm),
            FormAlert(error),
          ],
          const SizedBox(height: SpendlySpacing.md),
          SpendlyButton(
            label: 'Salvar',
            expand: true,
            loading: _busy,
            onPressed: _balance == null || !_loaded ? null : _save,
          ),
        ],
      ),
    );
  }
}
